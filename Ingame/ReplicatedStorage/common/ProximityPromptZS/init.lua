local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local common = game.ReplicatedStorage.common
local Packages = game.ReplicatedStorage.Packages
local redEvents = game.ReplicatedStorage.common.RedEvents
local PromptUI = script.PromptUI
local Complete = PromptUI.Complete
local PromptGroup = PromptUI.PromptGroup
local NoProgressFrame = PromptGroup.NoProgressFrame
local ProgressSliceFrame = PromptGroup.ProgressSliceFrame
local ProgressFrame = ProgressSliceFrame.ProgressFrame
local Button = PromptUI.Button
local InputFrame = ProgressFrame.InputFrame
local inputFrame = NoProgressFrame.InputFrame

local highlight = Instance.new("Highlight")

local Signal = require(common.Signal)
local Streamable = require(Packages.Streamable).Streamable
local PromptLayout = require(script.PromptLayout)
local BindUtil
local InputLabel
local Fusion
local SkillTreeData

if not RunService:IsServer() then
	BindUtil = require(common.BindUtil)
	InputLabel = require(common.InputLabel)
	Fusion = require(Packages.Fusion)
	SkillTreeData = require("@game/ReplicatedStorage/common/skillTree/SkillTreeData")

	task.spawn(function()
		highlight.FillTransparency = 1
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	end)
end

local ReplicateProximityPrompt = require(redEvents.General.ReplicateProximityPrompt)
local isServer = RunService:IsServer()
local xScale = 0.15
local yScale = 0.05
local v = 0
local currentProgress = 0
local currentActive = false
local lastBottomClearance = 0
local flag = false
local valuesByKey = {}
local valuesByKey2 = {}
local byPlayer = {}
local currentText = ""
local currentText2 = ""
local flag2 = false
local openedPrompt
local flag3 = true
local set = {}

local COMPLETE_SCALE = PromptLayout.COMPLETE_SCALE
local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tween = TweenService:Create(Complete, tweenInfo, { BackgroundTransparency = 1 })

local set2 = {
	Position = true,
	Part = true,
	Range = true,
	Obstructable = true,
	ObstructionIgnoreList = true,
	HoldTime = true,
	ResetOnRelease = true,
	ActionText = true,
	ObjectText = true,
	Enabled = true,
	Players = true,
	PlayerFlag = true,
	FlagValue = true,
}

local ProximityPromptZS = {}

ProximityPromptZS.openedPrompt = nil

local function matchesPlayer(player, player2): boolean -- 2 equivalent calls inferred from this helper
	return not player.PlayerFlag or (player2:GetAttribute(player.PlayerFlag) == true) == player.FlagValue
end

local function isInteractionSuppressed(): boolean -- 6 equivalent calls inferred from this helper
	return next(set) ~= nil
end

function ProximityPromptZS:__index(key)
	local result = rawget(self, key)
	if set2[key] then
		return rawget(self, "Properties")[key]
	elseif result ~= nil then
		return result
	end
	return ProximityPromptZS[key]
end

function ProximityPromptZS:__newindex(key, value)
	local result = rawget(self, key)
	if set2[key] then
		self:_SetProperty(key, value)
	elseif result ~= nil then
		self[key] = value
	else
		ProximityPromptZS[key] = value
	end
	return self
end

function ProximityPromptZS.new(propertyTable, identifier: string?)
	local identifier2 = identifier or HttpService:GenerateGUID(false)

	assert(propertyTable ~= nil, "Must pass a property table")
	assert(
		propertyTable.Position ~= nil or propertyTable.Part ~= nil or not isServer,
		"Must pass either a Part or a Position"
	)

	assert(propertyTable.ActionText ~= nil and propertyTable.ObjectText ~= nil, "Must pass ActionText and ObjectText")
	if propertyTable.Part then
		assert(
			typeof(propertyTable.Part) == "Instance" and propertyTable.Part:IsA("BasePart"),
			"Part must be a BasePart"
		)
	end

	if propertyTable.Position then
		assert(typeof(propertyTable.Position) == "Vector3", "Position must be of type Vector3")
	elseif not isServer and not propertyTable.Part then
		propertyTable.Part = getUnreplicatedPart(identifier2)
	end

	local v = {
		Position = propertyTable.Position,
		Part = propertyTable.Part,
		Range = propertyTable.Range or 4,
		Obstructable = propertyTable.Obstructable == nil or propertyTable.Obstructable,
		ObstructionIgnoreList = propertyTable.ObstructionIgnoreList,
		HoldTime = propertyTable.HoldTime or 0.75,
		ResetOnRelease = propertyTable.ResetOnRelease ~= nil and propertyTable.ResetOnRelease,
		ActionText = propertyTable.ActionText,
		ObjectText = propertyTable.ObjectText,
		Enabled = propertyTable.Enabled == nil or propertyTable.Enabled,
		Players = propertyTable.Players,
		PlayerFlag = propertyTable.PlayerFlag,
		FlagValue = propertyTable.FlagValue,
	}

	local self = {
		_Identifier = identifier2,
		Properties = v,
		_IsLocal = not isServer and propertyTable.LocalOnly == true,
	}

	self.Triggered = Signal.new()
	self.InteractBegan = Signal.new()
	self.InteractEnded = Signal.new()

	valuesByKey[self._Identifier] = self

	if isServer then
		if v.Part then
			CollectionService:AddTag(v.Part, identifier2)
		end

		local v2 = {
			Type = "Add",
			Identifier = self._Identifier,
			PropertyTable = v,
		}
		if v.Players then
			ReplicateProximityPrompt:FireClients(v.Players, v2)
		else
			ReplicateProximityPrompt:FireAllClients(v2)
		end
		valuesByKey2[identifier2] = v2
	end

	if not isServer and not self._IsLocal then
		self.Triggered:Connect(function()
			ReplicateProximityPrompt:FireServer({
				Type = "Triggered",
				Identifier = self._Identifier,
			})
		end)

		self.InteractBegan:Connect(function()
			ReplicateProximityPrompt:FireServer({
				Type = "InteractBegin",
				Identifier = self._Identifier,
			})
		end)

		self.InteractEnded:Connect(function()
			ReplicateProximityPrompt:FireServer({
				Type = "InteractEnd",
				Identifier = self._Identifier,
			})
		end)
	end

	return setmetatable(self, ProximityPromptZS)
end

function ProximityPromptZS:Destroy()
	self.Triggered:DisconnectAll()
	self.InteractBegan:DisconnectAll()
	self.InteractEnded:DisconnectAll()

	if isServer then
		ReplicateProximityPrompt:FireAllClients({
			Type = "Destroy",
			Identifier = self._Identifier,
		})
		valuesByKey2[self._Identifier] = nil
	end

	valuesByKey[self._Identifier] = nil
end

function ProximityPromptZS:GetPromptByIdentifier(key)
	return valuesByKey[key]
end

function ProximityPromptZS:_SetProperty(key: string, value)
	if set2[key] then
		self.Properties[key] = value

		if isServer then
			local v = {
				Type = "PropertyChanged",
				Identifier = self._Identifier,
				Index = key,
				Value = value,
			}
			if self.Properties.Players == nil then
				ReplicateProximityPrompt:FireAllClients(v)
			else
				ReplicateProximityPrompt:FireClients(self.Properties.Players, v)
			end
		elseif key == "ActionText" or key == "ObjectText" then
			if ProximityPromptZS.openedPrompt == self then
				setText(self.ActionText, self.ObjectText)
			end
		elseif key == "Part" and not value then
			self.Properties[key] = getUnreplicatedPart(self._Identifier)
		end
	end
end

function easeOutQuad(t: number): number
	return 1 - (1 - t) * (1 - t)
end

function doComplete()
	Complete.BackgroundTransparency = 0
	Complete.Size = UDim2.new(0, NoProgressFrame.AbsoluteSize.X, 0, NoProgressFrame.AbsoluteSize.Y)
	Complete.Visible = true

	Complete:TweenSize(
		UDim2.new(
			0,
			NoProgressFrame.AbsoluteSize.X * COMPLETE_SCALE,
			0,
			NoProgressFrame.AbsoluteSize.Y * COMPLETE_SCALE
		),
		"Out",
		"Quad",
		0.15,
		true
	)

	tween:Play()
end

tween.Completed:Connect(function(playbackState)
	if playbackState == Enum.PlaybackState.Completed then
		Complete.Visible = false
	end
end)

function setProgress(progress: number)
	currentProgress = progress
	local xOffset = xScale * PromptUI.AbsoluteSize.Y * progress
	ProgressSliceFrame.Size = UDim2.new(0, xOffset, 1, 0)
end

function updateWidth(xScale2: number)
	local _absoluteSize = PromptUI.AbsoluteSize
	xScale = xScale2

	PromptGroup:TweenSize(
		UDim2.new(xScale2, 0, yScale, 0),
		Enum.EasingDirection.Out,
		Enum.EasingStyle.Quad,
		0.5,
		true
	)
	ProgressFrame.Size = UDim2.new(0, xScale2 * PromptUI.AbsoluteSize.Y, 1, 0)
	Button.Size = UDim2.new(xScale2 * 1.5, 0, yScale * 2, 0)

	setProgress(currentProgress)
end

function updateScaleWidth()
	local function updateText(textFrame) -- 2 equivalent calls inferred from this helper
		textFrame:TweenSize(
			UDim2.new(v / yScale, 0, 1, 0),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0.5,
			true
		)
	end

	updateText(NoProgressFrame.TextFrame) -- inferred equivalent call
	updateText(ProgressFrame.TextFrame) -- inferred equivalent call

	updateWidth(v + yScale)
end

function updateTextScaleWidth()
	PromptGroup.Size = UDim2.new(xScale, 0, yScale, 0)
	local absoluteSize = PromptUI.AbsoluteSize
	local y = NoProgressFrame.TextFrame.HeaderLabel.TextBounds.Y
	local y2 = NoProgressFrame.TextFrame.TextLabel.TextBounds.Y
	local font = NoProgressFrame.TextFrame.HeaderLabel.Font

	local x = TextService:GetTextSize(currentText, y, font, Vector2.new(math.huge, y)).X

	local textSize = TextService:GetTextSize(currentText2, y2, font, Vector2.new(math.huge, y2))
	local x2 = textSize.X
	v = math.max(x, x2) / absoluteSize.Y + 0.0075
end

function setText(text: string, text2: string)
	currentText = text
	currentText2 = text2

	updateTextScaleWidth()
	updateScaleWidth()

	local function updateText(textFrame) -- 2 equivalent calls inferred from this helper
		textFrame.HeaderLabel.Text = text
		textFrame.TextLabel.Text = text2
	end

	updateText(NoProgressFrame.TextFrame) -- inferred equivalent call
	updateText(ProgressFrame.TextFrame) -- inferred equivalent call
end

local v2
function setPromptVisible(active: boolean)
	local startTime = os.clock()

	Button.Active = active

	if active and not currentActive then
		local v = os.clock() * 100
		v2 = v

		task.defer(function()
			local result = easeOutQuad(0 / 0.5)
			repeat
				local numberSequence = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5 - result * 0.5 - 0.001, 1),
					NumberSequenceKeypoint.new(0.5 - result * 0.5, 0),
					NumberSequenceKeypoint.new(0.5 + result * 0.5, 0),
					NumberSequenceKeypoint.new(0.5 + result * 0.5 + 0.001, 1),
					NumberSequenceKeypoint.new(1, 1),
				})
				PromptGroup.UIGradient.Transparency = numberSequence
				RunService.Heartbeat:Wait()
				local elapsed = os.clock() - startTime
				result = easeOutQuad(elapsed / 0.5)
			until elapsed >= 0.5 or result * 0.5 + 0.001 >= 0.5 or v2 ~= v
			if v2 == v then
				PromptGroup.UIGradient.Transparency = NumberSequence.new(0)
			end
		end)
	elseif not active and currentActive then
		local v = os.clock() * 100
		v2 = v

		task.defer(function()
			local result = easeOutQuad(0 / 0.5)
			repeat
				if result >= 0.002 then
					local numberSequence = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(result * 0.5 - 0.001, 1),
						NumberSequenceKeypoint.new(result * 0.5, 0),
						NumberSequenceKeypoint.new(1 - result * 0.5, 0),
						NumberSequenceKeypoint.new(1 - result * 0.5 + 0.001, 1),
						NumberSequenceKeypoint.new(1, 1),
					})
					PromptGroup.UIGradient.Transparency = numberSequence
				end
				RunService.RenderStepped:Wait()
				local elapsed = os.clock() - startTime
				result = easeOutQuad(elapsed / 0.5)
			until elapsed >= 0.5 or result * 0.5 + 0.001 >= 0.5 or v2 ~= v
			if v2 == v then
				PromptGroup.UIGradient.Transparency = NumberSequence.new(1)
			end
		end)
	end
	currentActive = active
end

function setPrompt(openedPrompt)
	ProximityPromptZS.openedPrompt = openedPrompt

	highlight.Adornee = nil
	if openedPrompt.Part then
		local parent = openedPrompt.Part.Parent
		if openedPrompt.Part:GetAttribute("Highlight") then
			highlight.Adornee = openedPrompt.Part
		elseif parent and parent:GetAttribute("Highlight") then
			highlight.Adornee = parent
		else
			highlight.Adornee = nil
		end
	end

	setText(openedPrompt.ActionText, openedPrompt.ObjectText)
	setPromptVisible(true)
	setProgress(0)
end

function removePrompt()
	ProximityPromptZS.openedPrompt = nil
	highlight.Adornee = nil
	setPromptVisible(false)
	setProgress(0)
end

function ProximityPromptZS.SetInteractionSuppressed(value: string, interactionSuppressed: boolean)
	assert(type(value) == "string" and value ~= "", "A non-empty suppression reason is required")
	if isServer then
		return
	end

	if interactionSuppressed then
		set[value] = true
	else
		set[value] = nil
	end
	if isInteractionSuppressed() then -- inferred equivalent call
		if openedPrompt and flag2 then
			openedPrompt.InteractEnded:Fire()
		end
		flag = false
		flag3 = true
		flag2 = false
		openedPrompt = nil
		removePrompt()
	end
end

function ProximityPromptZS.IsInteractionSuppressed()
	return not isServer and isInteractionSuppressed() -- inferred equivalent call
end

function getUnreplicatedPart(tag: string)
	local unreplicatedPart = CollectionService:GetTagged(tag)[1]
	while unreplicatedPart == nil do
		unreplicatedPart = CollectionService:GetInstanceAddedSignal(tag):Wait()
	end
	return unreplicatedPart
end

local function updatePosition(flag: boolean?)
	local lift = PromptLayout.lift(PromptUI.AbsoluteSize.Y, yScale, lastBottomClearance)
	local udim = UDim2.new(0.5, 0, PromptLayout.CENTER_Y, -lift)

	local tweenInfo = TweenInfo.new(if flag then 0.2 else 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, instance in { PromptGroup, Complete, Button } do
		TweenService:Create(instance, tweenInfo, { Position = udim }):Play()
	end
end

function ProximityPromptZS.SetBottomClearance(bottomClearance: number)
	if isServer or bottomClearance == lastBottomClearance then
		return
	end
	lastBottomClearance = bottomClearance
	updatePosition(currentActive)
end

PromptUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	updateWidth(xScale)
	updatePosition()
end)

if not isServer then
	PromptUI.Parent = game.Players.LocalPlayer.PlayerGui
end

local function updateInterfaceScale(inputMethod) -- 1 equivalent call inferred from this helper
	local _size = PromptGroup.Size
	if inputMethod == "Touch" then
		yScale = 0.1
	else
		yScale = 0.05
	end
	updateTextScaleWidth()
	updateScaleWidth()
	updatePosition()
end

if not isServer then
	local promptInteract = InputLabel.new("PromptInteract", 3, Color3.fromRGB(9, 39, 65))
	promptInteract.UIObject.AnchorPoint = Vector2.new(0.5, 0.5)
	promptInteract.UIObject.Position = UDim2.new(0.5, 0, 0.5, 0)
	promptInteract.UIObject.Size = UDim2.new(0.7, 0, 0.7, 0)
	promptInteract.UIObject.Parent = InputFrame

	local promptInteract2 = InputLabel.new("PromptInteract", 3, Color3.new(1, 1, 1))
	promptInteract2.UIObject.AnchorPoint = Vector2.new(0.5, 0.5)
	promptInteract2.UIObject.Position = UDim2.new(0.5, 0, 0.5, 0)
	promptInteract2.UIObject.Size = UDim2.new(0.7, 0, 0.7, 0)
	promptInteract2.UIObject.Parent = inputFrame

	updateInterfaceScale(BindUtil.getInputMethod()) -- inferred equivalent call
	BindUtil.InputMethodChanged:Connect(updateInterfaceScale)

	local function updateTouchButtonVisibility(inputMethod) -- 1 equivalent call inferred from this helper
		Button.Visible = inputMethod == "Touch"
	end
	updateTouchButtonVisibility(BindUtil.getInputMethod()) -- inferred equivalent call
	BindUtil.InputMethodChanged:Connect(updateTouchButtonVisibility)

	BindUtil.new("PromptInteract", function()
		if isInteractionSuppressed() then -- inferred equivalent call
			return
		end
		flag = true
	end, function()
		flag = false
		flag3 = true
	end)

	Button.MouseButton1Down:Connect(function()
		if isInteractionSuppressed() then -- inferred equivalent call
			return
		end
		flag = true
	end)
	Button.MouseButton1Up:Connect(function()
		flag = false
		flag3 = true
	end)
	Button.MouseLeave:Connect(function()
		flag = false
		flag3 = true
	end)
end

RunService:BindToRenderStep("ProximityPromptProgress", Enum.RenderPriority.Camera.Value - 1, function(dt: number)
	if isInteractionSuppressed() then -- inferred equivalent call
		if ProximityPromptZS.openedPrompt or currentActive then
			removePrompt()
		end
		flag = false
		return
	end

	if ProximityPromptZS.openedPrompt then
		local interactSpeedMult = 1
		if SkillTreeData and SkillTreeData.InteractSpeedMult then
			interactSpeedMult = Fusion.peek(SkillTreeData.InteractSpeedMult)
		end

		if flag and flag3 then
			if not flag2 or ProximityPromptZS.openedPrompt ~= openedPrompt then
				ProximityPromptZS.openedPrompt.InteractBegan:Fire()
				openedPrompt = ProximityPromptZS.openedPrompt
				flag2 = true
			end

			if not flag and flag2 then
				if openedPrompt then
					openedPrompt.InteractEnded:Fire()
				end
				flag2 = false
			end
			setProgress(
				math.min(currentProgress + dt * interactSpeedMult / ProximityPromptZS.openedPrompt.HoldTime, 1)
			)
			if currentProgress == 1 and ProximityPromptZS.openedPrompt.Enabled then
				ProximityPromptZS.openedPrompt.Triggered:Fire(game.Players.LocalPlayer)

				flag3 = false
				doComplete()
				setProgress(0)
			end
		else
			if flag2 and flag3 then
				ProximityPromptZS.openedPrompt.InteractEnded:Fire()
				flag2 = false
				if ProximityPromptZS.openedPrompt.ResetOnRelease then
					currentProgress = 0
				end
			end
			setProgress(
				math.max(currentProgress - dt * 2 * interactSpeedMult / ProximityPromptZS.openedPrompt.HoldTime, 0)
			)
		end
	elseif openedPrompt and flag3 then
		openedPrompt.InteractEnded:Fire()
		openedPrompt = nil
	end
end)

if isServer then
	local function logTriggeredReject(player, p, key: string)
		if typeof(p) ~= "table" or p.Type ~= "Triggered" then
			return
		end
		local flag = type(p.Identifier) == "string" and #p.Identifier <= 128

		local v = flag and (valuesByKey[p.Identifier] ~= nil or valuesByKey2[p.Identifier] ~= nil)

		local v3 = if v then p.Identifier else flag and "<unregistered>" or "<invalid>"

		local text = if flag and not v then string.format("submittedIdentifier=%q", p.Identifier) else nil

		local v4 = byPlayer[player]
		if not v4 then
			v4 = {}
			byPlayer[player] = v4
		end
		local v5 = v4[v3]
		if not v5 then
			v5 = {}
			v4[v3] = v5
		end

		local now = os.clock()
		local entry = v5[key]
		if not entry or now - entry >= 10 then
			v5[key] = now
			warn(
				string.format(
					"[ProximityPromptZS] Trigger rejected: player=%s identifier=%s reason=%s%s",
					player.Name,
					v3,
					key,
					text and string.format(" detail=%s", text) or ""
				)
			)
		end
	end

	Players.PlayerRemoving:Connect(function(player)
		byPlayer[player] = nil
	end)

	local function canPlayerUsePrompt(player, p)
		if typeof(p) ~= "table" or typeof(p.Identifier) ~= "string" or typeof(p.Type) ~= "string" then
			return false, nil, "invalidPacket"
		end
		if p.Type ~= "Triggered" and p.Type ~= "InteractBegin" and p.Type ~= "InteractEnd" then
			return false, nil, "invalidType"
		end

		local value = valuesByKey[p.Identifier]
		if not value then
			return false, nil, "noPrompt"
		end
		if p.Type == "InteractEnd" then
			return true, value
		end
		if not value.Enabled or not matchesPlayer(value, player) then -- inferred equivalent call
			return false, nil, "disabled"
		end
		if value.Players and not table.find(value.Players, player) then
			return false, nil, "notAllowed"
		end

		local character = player.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not player:IsDescendantOf(Players) or not humanoidRootPart or not humanoidRootPart:IsA("BasePart") then
			return false, nil, "noCharacter"
		end

		local position = value.Position
		if not position and value.Part and value.Part:IsA("BasePart") then
			position = value.Part.Position
		end
		local range = value.Range
		if typeof(position) ~= "Vector3" or type(range) ~= "number" or range < 0 then
			return false, nil, "noPosition"
		end
		if (humanoidRootPart.Position - position).Magnitude > range + 3 then
			return false, nil, "tooFar"
		end

		if value.Obstructable then
			local raycastParams = RaycastParams.new()
			local filterDescendantsInstances = { character }
			local ignore = workspace:FindFirstChild("Ignore")
			if ignore then
				table.insert(filterDescendantsInstances, ignore)
			end
			for _, obstructionIgnore in value.ObstructionIgnoreList or {} do
				if typeof(obstructionIgnore) == "Instance" then
					table.insert(filterDescendantsInstances, obstructionIgnore)
				end
			end
			raycastParams.FilterDescendantsInstances = filterDescendantsInstances
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			if workspace:Raycast(position, humanoidRootPart.Position - position, raycastParams) then
				return false, nil, "obstructed"
			end
		end

		return true, value
	end

	if RunService:IsStudio() then
		ProximityPromptZS.DebugValidatePacket = canPlayerUsePrompt
	end

	ReplicateProximityPrompt:SetServerListener(function(player, p)
		if p then
			local success, prompt, v = canPlayerUsePrompt(player, p)
			if success and prompt then
				if p.Type == "Triggered" then
					prompt.Triggered:Fire(player)
				elseif p.Type == "InteractBegin" then
					prompt.InteractBegan:Fire(player)
				elseif p.Type == "InteractEnd" then
					prompt.InteractEnded:Fire(player)
				end
			elseif v then
				logTriggeredReject(player, p, v)
			end
		else
			for _, value in valuesByKey2 do
				if not value.PropertyTable.Players or table.find(value.PropertyTable.Players, player) then
					ReplicateProximityPrompt:FireClient(player, value)
				end
			end
		end
	end)
else
	local localPlayer = game.Players.LocalPlayer

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = { workspace.Ignore, localPlayer.Character }
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	task.defer(function()
		while task.wait(0.1) do
			if isInteractionSuppressed() then -- inferred equivalent call
				if ProximityPromptZS.openedPrompt or currentActive then
					removePrompt()
				end
			elseif localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
				local humanoidRootPart = localPlayer.Character.HumanoidRootPart
				local position = humanoidRootPart.Position
				local lookVector = workspace.CurrentCamera.CFrame.LookVector
				local cframePosition = workspace.CurrentCamera.CFrame.Position

				local list = {}

				for _, prompt in valuesByKey do
					if prompt.Enabled and matchesPlayer(prompt, localPlayer) then -- inferred equivalent call
						local position2 = prompt.Position
						if not position2 and prompt.Part then
							position2 = prompt.Part.Position
						end

						if position2 then
							local distance = (position - position2).Magnitude
							if distance <= prompt.Range then
								if prompt.Obstructable then
									raycastParams.FilterDescendantsInstances = {
										workspace.Ignore,
										localPlayer.Character,
									}
									if prompt.ObstructionIgnoreList then
										local filterDescendantsInstances = table.move(
											prompt.ObstructionIgnoreList,
											1,
											#prompt.ObstructionIgnoreList,
											#raycastParams.FilterDescendantsInstances + 1,
											raycastParams.FilterDescendantsInstances
										)
										raycastParams.FilterDescendantsInstances = filterDescendantsInstances
									end

									if workspace:Raycast(
										position2,
										position - position2,
										raycastParams
									) then
										continue
									end
								end

								table.insert(list, {
									Prompt = prompt,
									Position = position2,
									Distance = distance,
								})
							end
						end
					end
				end

				local prompt
				local minAngle
				local distance

				local raycastParams2 = RaycastParams.new()
				raycastParams2.FilterDescendantsInstances = { workspace.Ignore, localPlayer.Character }
				raycastParams2.FilterType = Enum.RaycastFilterType.Exclude

				local raycastResult = workspace:Raycast(cframePosition, lookVector * 35, raycastParams2)

				if raycastResult then
					local instance = raycastResult.Instance
					local list2 = {}
					local list3 = {}
					local list4 = {}

					for _, item in list do
						if item ~= nil and item.Prompt ~= nil and item.Prompt.Part ~= nil then
							local parent = item.Prompt.Part.Parent

							if item.Prompt.Part == instance then
								table.insert(list4, item)
							elseif instance.Parent == parent then
								table.insert(list3, item)
							elseif instance:IsDescendantOf(parent) then
								table.insert(list2, item)
							end
						end
					end

					if #list4 ~= 0 then
						list = list4
					elseif #list3 ~= 0 then
						list = list3
					elseif #list2 ~= 0 then
						list = list2
					end
				end

				for _, item in ipairs(list) do
					local direction = (item.Position - position).Unit
					local dot = lookVector:Dot(direction)
					dot = math.clamp(dot, -1, 1)
					local angle = math.acos(dot)

					if not prompt then
						prompt = item.Prompt
						minAngle = angle
						distance = item.Distance
					elseif angle < minAngle or angle == minAngle and distance > item.Distance then
						prompt = item.Prompt
						minAngle = angle
						distance = item.Distance
					end
				end

				if prompt ~= nil then
					if ProximityPromptZS.openedPrompt ~= prompt then
						setPrompt(prompt)
					end
				elseif currentActive then
					removePrompt()
				end
			elseif currentActive then
				removePrompt()
			end
		end
	end)

	ReplicateProximityPrompt:SetClientListener(
		function(data)
			if data.Type == "Add" then
				ProximityPromptZS.new(data.PropertyTable, data.Identifier)
			elseif data.Type == "Destroy" then
				local instance = valuesByKey[data.Identifier]
				if instance then
					instance:Destroy()
				end
			elseif data.Type == "PropertyChanged" then
				local value = valuesByKey[data.Identifier]
				if value then
					value:_SetProperty(data.Index, data.Value)
				end
			end
		end
	)

	ReplicateProximityPrompt:FireServer()
end

return ProximityPromptZS