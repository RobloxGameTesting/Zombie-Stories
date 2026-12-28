local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Helpers = require(script.Helpers)
local Janitor = require(ReplicatedStorage.common.Janitor)
local NPCRegistry = require(ReplicatedStorage.common.NPCRegistry)
local VFXEvent = require(ReplicatedStorage.common.RedEvents.General.VFXEvent)
local VFXRequestStates = require(ReplicatedStorage.common.RedEvents.General.VFXRequestStates)

local VFX = {}

local isServer = RunService:IsServer()
local childNames = { "place", "arc", "chapter" }

local key = {}

local functions = {
	BasePart = function(part)
		return part.CFrame
	end,
	Attachment = function(attachment)
		return attachment.WorldCFrame
	end,
	Model = function(instance): CFrame
		return instance:GetPivot()
	end,
}

local byName = {}
local nameSet = {}
local object = setmetatable({}, { __mode = "k" })
local states = {}
local playerSet = {}

local function findEffectModule(name: string)
	local vfxes = { script.Effects }
	for _, childName in childNames do
		local child = ReplicatedStorage:FindFirstChild(childName)
		table.insert(vfxes, child and child:FindFirstChild("VFX"))
	end

	local parts = string.split(name, "/")
	for _, vfx in vfxes do
		local moduleScript = vfx
		for _, childName in parts do
			moduleScript = moduleScript and moduleScript:FindFirstChild(childName)
		end
		if moduleScript and moduleScript:IsA("ModuleScript") then
			return moduleScript
		end
	end
	return nil
end

local function loadEffect(name: string)
	if byName[name] then
		return byName[name]
	end
	local effectModule = findEffectModule(name)
	if not effectModule then
		if not nameSet[name] then
			nameSet[name] = true
			warn("[VFX] No effect named " .. name)
		end
		return nil
	end
	local success, result = pcall(require, effectModule)
	if not success or type(result) ~= "table" or type(result.Play) ~= "function" then
		warn(("[VFX] %s did not load: %s"):format(name, tostring(result)))
		return nil
	end
	byName[name] = result
	return result
end

local function isNPC(p): boolean -- 3 equivalent calls inferred from this helper
	return type(p) == "table" and p.UID ~= nil
end

local function newSubject(kind: string, object, ended: boolean?, callback, endSignals)
	local cframe = callback() or CFrame.new()
	return {
		Kind = kind,
		Key = object,
		Object = object,
		Ended = ended,
		EndSignals = endSignals,
		GetCFrame = function()
			cframe = callback() or cframe
			return cframe
		end,
	}
end

local function describeTarget(source)
	local typeName = typeof(source)
	if typeName == "Vector3" or typeName == "CFrame" then
		local cframe = if typeName == "Vector3" then CFrame.new(source) else source
		return {
			Kind = "Position",
			Key = key,
			EndSignals = {},
			GetCFrame = function()
				return cframe
			end,
		}
	elseif isNPC(source) then -- inferred equivalent call
		return newSubject("NPC", source, source.IsDead or source._Destroyed, function()
			local hrp = source.HRP
			return hrp and hrp.Parent and hrp.CFrame
		end, { source.Died, source.Destroyed })
	end
	if typeName ~= "Instance" then
		return nil
	end

	local instance = if source:IsA("Player") then source.Character else source
	for className, fn in functions do
		if instance and instance:IsA(className) then
			local humanoid = instance:FindFirstChildOfClass("Humanoid")
			return newSubject("Instance", instance, not instance:IsDescendantOf(game), function()
				return instance:IsDescendantOf(game) and fn(instance)
			end, { instance.Destroying, humanoid and humanoid.Died })
		end
	end
	return nil
end

local function stop(record)
	if record.Stopped then
		return
	end
	record.Stopped = true

	local entry = object[record.Key]
	if entry then
		entry[record] = nil
		if next(entry) == nil then
			object[record.Key] = nil
		end
	end
	local state = record.StateKey and states[record.StateKey]
	if state and state.Record == record then
		state.Record = nil
	end
	record.Janitor:Destroy()
end

local function resolveRepeat(name: string, effect, data): boolean
	local repeatPolicy = effect.RepeatPolicy
	if repeatPolicy ~= "Restart" and repeatPolicy ~= "Ignore" then
		return true
	end
	for k in table.clone(object[data.Key] or {}) do
		if k.Name == name then
			if repeatPolicy == "Ignore" then
				return false
			end
			stop(k)
		end
	end
	return true
end

local function newContext(record, data, params)
	local janitor = record.Janitor
	local context = {
		Target = data.Object,
		Kind = data.Kind,
		GetCFrame = data.GetCFrame,
		Janitor = janitor,
		Helpers = Helpers,
	}

	function context.Finish()
		stop(record)
	end

	function context.Delay(duration: number, callback)
		task.delay(duration, function()
			if not record.Stopped then
				callback()
			end
		end)
	end

	function context.TimeLeft(p: number?)
		if params.EndsAt then
			return math.max(0, params.EndsAt - workspace:GetServerTimeNow())
		end
		return params.Duration or p or 0
	end

	function context.NewHost(cframe: CFrame, size: Vector3?)
		local vfxHost = Instance.new("Part")
		vfxHost.Name = "VFXHost"
		vfxHost.Anchored = true
		vfxHost.CanCollide = false
		vfxHost.CanQuery = false
		vfxHost.CanTouch = false
		vfxHost.CastShadow = false
		vfxHost.Transparency = 1
		vfxHost.Size = size or Vector3.one
		vfxHost.CFrame = cframe
		vfxHost.Parent = workspace:FindFirstChild("Ignore") or workspace
		return janitor:Add(vfxHost, "Destroy")
	end

	return context
end

local function start(name: string, source, params, flag: boolean?)
	local effect = loadEffect(name)
	local data = effect and describeTarget(source)
	if not data or data.Ended and not effect.OutlivesTarget then
		return nil
	end
	local currentCamera = workspace.CurrentCamera
	if
		not flag
		and effect.MaxDistance
		and currentCamera
		and (currentCamera.CFrame.Position - data.GetCFrame().Position).Magnitude > effect.MaxDistance
	then
		return nil
	end

	if not resolveRepeat(name, effect, data) then
		return nil
	end

	params = params or {}
	local record = {
		Name = name,
		Effect = effect,
		Key = data.Key,
		Source = source,
		Janitor = Janitor.new(),
		Stopped = false,
	}
	record.Context = newContext(record, data, params)

	object[data.Key] = object[data.Key] or {}
	object[data.Key][record] = true
	if not effect.OutlivesTarget then
		for _, endSignal in data.EndSignals do
			record.Janitor:Add(
				endSignal:Connect(function()
					stop(record)
				end),
				"Disconnect"
			)
		end
	end

	local success, result = pcall(effect.Play, record.Context, params)
	if not success then
		warn(("[VFX] %s failed: %s"):format(name, tostring(result)))
		stop(record)
		return nil
	end
	return record
end

local function toWire(p) -- 2 equivalent calls inferred from this helper
	if isNPC(p) then -- inferred equivalent call
		return { VFXNpcId = p.UID }
	end
	return p
end

local function fromWire(p) -- 2 equivalent calls inferred from this helper
	if type(p) == "table" and p.VFXNpcId then
		return NPCRegistry:GetNPC(p.VFXNpcId) or NPCRegistry:WaitForNPC(p.VFXNpcId, 5)
	end
	return p
end

local function send(instance, p)
	if not instance then
		VFXEvent:FireAllClients(p)
		return
	end
	local players = if typeof(instance) == "Instance" then { instance } else instance
	for _, player in players do
		VFXEvent:FireClient(player, p)
	end
end

local function stateMessage(key: string, state) -- 2 equivalent calls inferred from this helper
	return { Op = "SetState", Key = key, Effect = state.Effect, Target = state.Target, Params = state.Params }
end

local function applyState(stateKey: string, effect: string, p, params)
	local state = states[stateKey]
	local state2 = { Effect = effect, Params = params or {}, Record = state and state.Record }
	states[stateKey] = state2

	task.spawn(function()
		local source = fromWire(p) -- inferred equivalent call
		if states[stateKey] ~= state2 then
			return
		end

		local record = state2.Record
		if record and record.Name == effect and record.Source == source and record.Effect.Update then
			local success, result = pcall(record.Effect.Update, record.Context, state2.Params)
			if not success then
				warn(("[VFX] %s update failed: %s"):format(effect, tostring(result)))
			end
			return
		end
		if record then
			state2.Record = nil
			stop(record)
		end

		local record2 = source and start(effect, source, state2.Params, true)
		if record2 and not record2.Stopped then
			record2.StateKey = stateKey
			state2.Record = record2
		end
	end)
end

local function watchStateTarget(key: string, state, instance)
	local v
	if isNPC(instance) then -- inferred equivalent call
		v = instance.Died
	elseif typeof(instance) == "Instance" then
		v = instance.Destroying
	end

	return v and v:Connect(function()
		if states[key] == state then
			VFX.ClearState(key)
		end
	end)
end

function VFX.Play(effect: string, source, params, instance)
	if isServer then
		send(instance, { Op = "Play", Effect = effect, Target = toWire(source), Params = params }) -- inferred equivalent call
		return nil
	end
	local record = start(effect, source, params)
	if not record then
		return nil
	end

	local functions = {}
	function functions:Stop()
		stop(record)
	end
	function functions:IsPlaying(): boolean
		return not record.Stopped
	end
	return functions
end

function VFX.SetState(key: string, effect: string, instance, params, players)
	if not isServer then
		applyState(key, effect, instance, params)
		return
	end

	local state = states[key]
	if state and state.Connection then
		state.Connection:Disconnect()
	end
	local state2 = { Effect = effect, Target = toWire(instance), Params = params, Players = players } -- inferred equivalent call
	states[key] = state2
	state2.Connection = watchStateTarget(key, state2, instance)
	send(players, stateMessage(key, state2)) -- inferred equivalent call
end

function VFX.ClearState(key: string)
	local state = states[key]
	if not state then
		return
	end
	states[key] = nil

	if not isServer then
		if state.Record then
			stop(state.Record)
		end
		return
	end
	if state.Connection then
		state.Connection:Disconnect()
	end
	send(state.Players, { Op = "ClearState", Key = key })
end

if isServer then
	VFXRequestStates:SetServerListener(function(player)
		if playerSet[player] then
			return
		end
		playerSet[player] = true
		for k, state in states do
			local players = state.Players
			if not players or players == player or type(players) == "table" and table.find(players, player) then
				VFXEvent:FireClient(player, stateMessage(k, state)) -- inferred equivalent call
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		playerSet[player] = nil
	end)
else
	VFXEvent:SetClientListener(function(data)
		if data.Op == "Play" then
			task.spawn(function()
				local source = fromWire(data.Target) -- inferred equivalent call
				if source then
					start(data.Effect, source, data.Params)
				end
			end)
		elseif data.Op == "SetState" then
			applyState(data.Key, data.Effect, data.Target, data.Params)
		elseif data.Op == "ClearState" then
			VFX.ClearState(data.Key)
		end
	end)

	VFXRequestStates:FireServer()
end

return VFX