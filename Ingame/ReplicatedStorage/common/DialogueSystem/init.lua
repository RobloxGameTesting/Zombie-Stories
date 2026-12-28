local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Signal = require(ReplicatedStorage.common.Signal)
local DialogueDefaults = require(script.DialogueDefaults)
local DialogueUI = require(script.DialogueUI)

local DialogueSystem = {}
local class = {}
class.__index = class

local v
local integersById = {}
local random = Random.new()
local endTime = 0

local set = {
	[","] = true,
	["."] = true,
	["!"] = true,
	["?"] = true,
}

local byKeyCode = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.KeypadOne] = 1,
	[Enum.KeyCode.KeypadTwo] = 2,
	[Enum.KeyCode.KeypadThree] = 3,
	[Enum.KeyCode.KeypadFour] = 4,
}

local function disconnect(connection) -- 1 equivalent call inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function getPosition(instance)
	if not instance or not instance.Parent then
		return nil
	elseif instance:IsA("BasePart") then
		return instance.Position
	elseif instance:IsA("Model") then
		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart") or instance.PrimaryPart
		if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
			return humanoidRootPart.Position
		end
		local basePart = instance:FindFirstChildWhichIsA("BasePart", true)
		return basePart and basePart.Position or nil
	end
	return nil
end

local function splitGraphemes(line)
	local result = {}
	local success = pcall(function()
		for k, last in utf8.graphemes(line) do
			table.insert(result, string.sub(line, k, last))
		end
	end)
	if not success then
		for i = 1, #line do
			table.insert(result, string.sub(line, i, i))
		end
	end
	return result
end

function class:_stopNodeAnimation()
	if self._animationCleanup then
		local animationCleanup = self._animationCleanup
		self._animationCleanup = nil
		pcall(animationCleanup)
	end
end

function class:_resolveLine(value)
	if type(value) == "string" then
		return value
	elseif type(value) ~= "function" then
		warn(string.format("[DialogueSystem] Invalid line in tree %s", self.Tree.id))
		return ""
	end

	local success, result = pcall(value, self.Context)
	if not success then
		warn(string.format("[DialogueSystem] Line resolver failed in tree %s: %s", self.Tree.id, tostring(result)))
		return ""
	elseif type(result) ~= "string" then
		warn(string.format("[DialogueSystem] Line resolver returned %s in tree %s", type(result), self.Tree.id))
		return ""
	end
	return result
end

function class:_chooseGreeting()
	local greetings = self.Tree.greetings
	if not greetings or #greetings == 0 then
		return nil
	end

	local integer = integersById[self.Tree.id]
	local integer2

	if #greetings == 1 then
		integer2 = 1
	elseif integer then
		integer2 = random:NextInteger(1, #greetings - 1)
		if integer2 >= integer then
			integer2 += 1
		end
	else
		integer2 = random:NextInteger(1, #greetings)
	end
	integersById[self.Tree.id] = integer2
	return greetings[integer2]
end

function class:_getNodeLines(nodeId, node)
	local clone = table.clone(node.lines or {})
	if nodeId == self.Tree.root and self.Tree.greetings and #self.Tree.greetings > 0 then
		local greeting = self:_chooseGreeting()
		if #clone == 0 then
			table.insert(clone, greeting)
		else
			clone[1] = greeting
		end
	end
	if #clone == 0 then
		table.insert(clone, "")
	end

	local lines = table.create(#clone)
	for _, value in ipairs(clone) do
		table.insert(lines, self:_resolveLine(value))
	end
	return lines
end

function class:_playCurrentLine()
	self._typingGeneration += 1
	local typingGeneration = self._typingGeneration
	local line = self._lines[self._lineIndex] or ""
	local result = splitGraphemes(line)
	self._typing = #result > 0
	self.UI:SetLine(line, if self._typing then 0 else -1)

	if not self._typing then
		return
	end
	task.spawn(function()
		for visibleGraphemes, item in ipairs(result) do
			if self._stopped or typingGeneration ~= self._typingGeneration then
				return
			end
			self.UI:SetVisibleGraphemes(visibleGraphemes)
			self.UI:PlayTypeSound()
			local characterDelay = DialogueDefaults.CharacterDelay
			if set[item] then
				characterDelay += DialogueDefaults.PunctuationDelay
			end
			task.wait(characterDelay)
		end
		if not self._stopped and typingGeneration == self._typingGeneration then
			self._typing = false
		end
	end)
end

function class:_enterNode(nodeId)
	local node = self.Tree.nodes[nodeId]
	if not node then
		warn(string.format("[DialogueSystem] Tree %s is missing node %s", self.Tree.id, tostring(nodeId)))
		self:Stop("invalid-node")
		return
	end

	self:_stopNodeAnimation()
	self.UI:ClearOptions()
	self._optionsVisible = false
	self._nodeId = nodeId
	self._node = node
	self.Context.visited[nodeId] = (self.Context.visited[nodeId] or 0) + 1
	self._lines = self:_getNodeLines(nodeId, node)
	self._lineIndex = 1
	self.UI:SetSpeaker(node.speaker or self.Tree.speaker)
	self.UI:SetPortrait(node.portrait or self.Tree.portrait or "")

	if node.animation and self.Options.animationPlayer then
		local success, result = pcall(
			self.Options.animationPlayer,
			self.Context.npc,
			node.animation,
			Enum.AnimationPriority.Action
		)
		if success and type(result) == "function" then
			self._animationCleanup = result
		elseif not success then
			warn(string.format("[DialogueSystem] Animation player failed: %s", tostring(result)))
		end
	end

	self:_playCurrentLine()
end

function class:_visibleOptions()
	local result = {}
	for _, option in ipairs(self._node.options or {}) do
		local flag = true
		if option.condition then
			local success, result2 = pcall(option.condition, self.Context)
			if success then
				flag = result2 == true
			else
				warn(
					string.format(
						"[DialogueSystem] Option condition failed in %s/%s: %s",
						self.Tree.id,
						self._nodeId,
						result2
					)
				)
				flag = false
			end
		end

		if flag then
			table.insert(result, {
				text = option.text,
				action = option.action,
				style = option.style or "default",
			})
		end
	end

	if not self._node.noCancel then
		table.insert(result, {
			text = DialogueDefaults.CancelText,
			action = self.Tree.cancelAction or { kind = "end" },
			style = DialogueDefaults.CancelStyle,
		})
	end
	for index, v in ipairs(result) do
		v.index = index
	end
	return result
end

function class:_presentOptions()
	local options = self:_visibleOptions()
	if #options == 0 then
		self:Stop("completed")
		return
	end
	self._options = options
	self._optionsVisible = true
	self._confirmArmed = false
	self._stickArmed = true
	self._gamepadIndex = 1
	self.UI:SetOptions(options, function(p)
		self:_chooseOption(p)
	end)
	if UserInputService:GetLastInputType().Name:find("Gamepad", 1, true) then
		self.UI:SetSelectedIndex(self._gamepadIndex)
	else
		self.UI:SetSelectedIndex(0)
	end
end

function class:_invokeHandler(action)
	local handler = self.Options.handlers and self.Options.handlers[action.handler]
	if not handler then
		warn(string.format("[DialogueSystem] Unknown handler %s in tree %s", tostring(action.handler), self.Tree.id))
		self:Stop("unknown-handler")
		return
	end
	local context = self.Context
	self:Stop("invoked")
	task.defer(function()
		local success, result = pcall(handler, action.args, context)
		if not success then
			warn(string.format("[DialogueSystem] Handler %s failed: %s", tostring(action.handler), tostring(result)))
		end
	end)
end

function class:_performAction(action)
	if type(action) ~= "table" then
		warn(string.format("[DialogueSystem] Invalid action in %s/%s", self.Tree.id, self._nodeId))
	elseif action.kind == "goto" then
		self:_enterNode(action.node)
	elseif action.kind == "end" then
		self:Stop("selected-end")
	elseif action.kind == "invoke" then
		self:_invokeHandler(action)
	else
		warn(string.format("[DialogueSystem] Unknown action kind %s", tostring(action.kind)))
	end
end

function class:_chooseOption(key)
	if self._stopped or not self._optionsVisible then
		return
	end
	local option = self._options[key]
	if not option then
		return
	end
	self:_performAction(option.action)
end

function class:_moveGamepadSelection(p): boolean
	if self._stopped or not self._optionsVisible then
		return false
	end
	local selectedIndex = self.UI:GetSelectedIndex()
	self._gamepadIndex = math.clamp(
		(if selectedIndex > 0 then selectedIndex else self._gamepadIndex or 1) + p,
		1,
		#self._options
	)
	self.UI:SetSelectedIndex(self._gamepadIndex)
	return true
end

function class:_advance()
	if self._stopped or not self._ready or self._optionsVisible then
		return
	elseif self._typing then
		self._typingGeneration += 1
		self._typing = false
		self.UI:SetVisibleGraphemes(-1)
		return
	elseif self._lineIndex < #self._lines then
		self._lineIndex += 1
		self:_playCurrentLine()
		return
	elseif self._node.options then
		self:_presentOptions()
		return
	elseif self._node.completionAction then
		self:_performAction(self._node.completionAction)
		return
	end
	self:Stop("completed")
end

function class:_checkDistance()
	local character = self.Context.player.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local position = getPosition(self.Context.npc)
	if not humanoidRootPart or not humanoidRootPart:IsA("BasePart") or not position then
		self:Stop("missing-subject")
		return
	end
	local offset = humanoidRootPart.Position - position
	if offset:Dot(offset) > self._leaveRange * self._leaveRange then
		self:Stop("walked-away")
	end
end

function class:_bindLifetime()
	local character = self.Context.player.Character
	if not character then
		self:Stop("missing-character")
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		table.insert(
			self._connections,
			humanoid.Died:Connect(function()
				self:Stop("player-died")
			end)
		)
	end

	table.insert(
		self._connections,
		self.Context.player.CharacterRemoving:Connect(function(character2)
			if character2 == character then
				self:Stop("character-removed")
			end
		end)
	)

	table.insert(
		self._connections,
		self.Context.npc.AncestryChanged:Connect(function(_, parent)
			if not parent then
				self:Stop("npc-removed")
			end
		end)
	)

	table.insert(
		self._connections,
		self.Context.npc.Destroying:Connect(function()
			self:Stop("npc-destroyed")
		end)
	)

	local elapsed = 0
	table.insert(
		self._connections,
		RunService.Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed < DialogueDefaults.DistanceCheckInterval then
				return
			end
			elapsed = 0
			self:_checkDistance()
		end)
	)

	self._gamepadBound = true
	ContextActionService:BindActionAtPriority(
		"ZS_DialogueGamepad",
		function(_, userInputState, input)
			if self._stopped then
				return Enum.ContextActionResult.Pass
			end

			local keyCode = input.KeyCode
			if keyCode == Enum.KeyCode.ButtonA then
				if userInputState == Enum.UserInputState.Begin then
					if self._optionsVisible then
						if self._confirmArmed then
							local selectedIndex = self.UI:GetSelectedIndex()
							if selectedIndex > 0 then
								self._gamepadIndex = selectedIndex
								self:_chooseOption(selectedIndex)
							end
						end
					else
						self:_advance()
					end
					return Enum.ContextActionResult.Sink
				elseif userInputState == Enum.UserInputState.End then
					self._confirmArmed = true
					return Enum.ContextActionResult.Sink
				end
			elseif keyCode == Enum.KeyCode.ButtonB and userInputState == Enum.UserInputState.Begin then
				self:Interrupt()
				return Enum.ContextActionResult.Sink
			elseif userInputState == Enum.UserInputState.Begin and keyCode == Enum.KeyCode.DPadUp then
				if self:_moveGamepadSelection(-1) then
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			elseif userInputState == Enum.UserInputState.Begin and keyCode == Enum.KeyCode.DPadDown then
				if self:_moveGamepadSelection(1) then
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			elseif keyCode == Enum.KeyCode.Thumbstick1 and userInputState == Enum.UserInputState.Change then
				local y = input.Position.Y
				if math.abs(y) < 0.35 then
					self._stickArmed = true
				elseif self._stickArmed and math.abs(y) > 0.6 and self._optionsVisible then
					self._stickArmed = false
					self:_moveGamepadSelection(if y > 0 then -1 else 1)
				end
			end

			return Enum.ContextActionResult.Pass
		end,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.ButtonA,
		Enum.KeyCode.ButtonB,
		Enum.KeyCode.DPadUp,
		Enum.KeyCode.DPadDown,
		Enum.KeyCode.Thumbstick1
	)

	table.insert(
		self._connections,
		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if self._stopped then
				return
			end
			local keyCode = input.KeyCode
			if keyCode == Enum.KeyCode.Escape then
				self:Interrupt()
				return
			end
			if gameProcessed then
				return
			end
			if byKeyCode[keyCode] then
				endTime = os.clock() + 0.1
			end

			local entry = byKeyCode[keyCode]
			if entry and self._optionsVisible then
				self:_chooseOption(entry)
				return
			end
			if keyCode == Enum.KeyCode.E or keyCode == Enum.KeyCode.Space then
				self:_advance()
			end
		end)
	)
end

function class:Stop(value: string?)
	if self._stopped then
		return
	end
	self._stopped = true
	self._typingGeneration += 1
	local ready = self._ready
	self._ready = false
	if self._gamepadBound then
		self._gamepadBound = false
		ContextActionService:UnbindAction("ZS_DialogueGamepad")
	end
	if v == self then
		v = nil
	end
	self:_stopNodeAnimation()
	for _, connection in ipairs(self._connections) do
		disconnect(connection) -- inferred equivalent call
	end

	table.clear(self._connections)
	if self.UI then
		self.UI:Destroy()
	end
	if ready then
		DialogueSystem.ActiveChanged:Fire(false)
	end
	self.Finished:Fire(value or "stopped")
	task.defer(function()
		self.Finished:DisconnectAll()
	end)
end

function class:Interrupt()
	self:Stop("interrupted")
end

DialogueSystem.ActiveChanged = Signal.new()

function DialogueSystem.Start(options)
	assert(type(options) == "table", "DialogueSystem.Start expects an options table")
	assert(type(options.tree) == "table", "DialogueSystem.Start requires a tree")
	assert(typeof(options.npc) == "Instance", "DialogueSystem.Start requires an NPC Instance")
	if v then
		v:Stop("replaced")
	end

	local tree = options.tree
	assert(type(tree.id) == "string" and tree.id ~= "", "Dialogue tree requires an id")
	assert(
		type(tree.root) == "string" and type(tree.nodes) == "table" and tree.nodes[tree.root],
		"Dialogue tree root is missing"
	)

	local v2 = options.startNode
	if type(v2) ~= "string" or not tree.nodes[v2] then
		v2 = tree.root
	end
	local self = setmetatable({
		Tree = tree,
		Options = options,
		Context = {
			player = options.player or Players.LocalPlayer,
			data = options.data,
			npc = options.npc,
			visited = {},
			flags = options.flags or {},
			values = options.values or {},
		},
		Finished = Signal.new(),
		_connections = {},
		_animationCleanup = nil,
		_typing = false,
		_typingGeneration = 0,
		_options = {},
		_optionsVisible = false,
		_confirmArmed = false,
		_gamepadIndex = 1,
		_stickArmed = true,
		_stopped = false,
		_ready = false,
		_gamepadBound = false,
		_leaveRange = tree.leaveRange
			or (tree.interactRange or DialogueDefaults.InteractRange) + DialogueDefaults.LeaveRangePadding,
	}, class)

	local success, result = pcall(function()
		self.UI = DialogueUI.new({
			ClickSound = DialogueDefaults.ClickSound,
			Npc = options.npc,
			OnAdvance = function()
				self:_advance()
			end,
		})
		v = self
		self:_bindLifetime()
		if not self._stopped then
			self:_enterNode(v2)
		end
	end)
	if not success then
		local success2, result2 = pcall(self.Stop, self, "startup-failed")
		if not success2 then
			warn("[DialogueSystem] Failed to clean up startup:", result2)
		end
		error(result, 0)
	end
	if not self._stopped then
		self._ready = true
		DialogueSystem.ActiveChanged:Fire(true)
	end
	return self
end

function DialogueSystem.Stop(value: string?)
	if v then
		v:Stop(value or "host-stopped")
	end
end

function DialogueSystem.IsActive(): boolean
	return v ~= nil and not v._stopped
end

function DialogueSystem.BlocksGameplayInput()
	return DialogueSystem.IsActive() or os.clock() <= endTime
end

return DialogueSystem