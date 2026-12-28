local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local DialogueDefaults = require(script.Parent.DialogueDefaults)
local StoryAudio = {}
local storyTypewriters = {}
local v = 1
local lastTime = -math.huge
local valuesByKey = {}
local audioDeviceOutput, currentState, dialogueDuck, tween

local endTimes = {}
local v2 = false
local player
local goldenHourGunfireTween

local function telephone(parent, sourceInstance)
	local function insert(targetInstance) -- 3 equivalent calls inferred from this helper
		targetInstance.Parent = parent
		local wire = Instance.new("Wire")
		wire.SourceInstance = sourceInstance
		wire.TargetInstance = targetInstance
		wire.Parent = targetInstance
		sourceInstance = targetInstance
	end
	local audioEqualizer = Instance.new("AudioEqualizer")
	audioEqualizer.MidRange = NumberRange.new(340, 3300)
	audioEqualizer.LowGain, audioEqualizer.MidGain, audioEqualizer.HighGain = -23, 2, -19
	insert(audioEqualizer) -- inferred equivalent call
	local audioCompressor = Instance.new("AudioCompressor")
	audioCompressor.Threshold, audioCompressor.Ratio = -16, 3
	audioCompressor.Attack, audioCompressor.Release, audioCompressor.MakeupGain = 0.01, 0.16, 2
	insert(audioCompressor) -- inferred equivalent call
	local audioDistortion = Instance.new("AudioDistortion")
	audioDistortion.Level = 0.045
	insert(audioDistortion) -- inferred equivalent call
	parent.SourceInstance = sourceInstance
end

local function mix()
	local storyVoiceVolume = math.clamp(LocalPlayer:GetAttribute("StoryVoiceVolume") or 1, 0, 1)
	if currentState then
		currentState.Player.Volume = storyVoiceVolume
	end
	if not currentState and not dialogueDuck then
		return
	end
	local primary = SoundService:FindFirstChild("Primary")
	local music = primary and primary:FindFirstChild("Music")
	if not music then
		return
	end
	if not dialogueDuck then
		dialogueDuck = Instance.new("EqualizerSoundEffect")
		dialogueDuck.Name = "DialogueDuck"
		dialogueDuck.LowGain, dialogueDuck.MidGain, dialogueDuck.HighGain = 0, 0, 0
		dialogueDuck.Parent = music
	end
	local goldenHourGunfire = primary:FindFirstChild("GoldenHourGunfire")
	local v = currentState and storyVoiceVolume > 0
	local v3 = if v then (if currentState.Ambient then -1.5 elseif goldenHourGunfire then -6 else -4) else 0
	if goldenHourGunfire then
		if goldenHourGunfireTween then
			goldenHourGunfireTween:Cancel()
		end
		goldenHourGunfireTween = TweenService:Create(goldenHourGunfire, TweenInfo.new(if v then 0.08 else 0.35), {
			Volume = if v and not currentState.Ambient then 0.35481338923357547 else 1,
		})
		goldenHourGunfireTween:Play()
	end
	if tween then
		tween:Cancel()
	end
	tween = TweenService:Create(dialogueDuck, TweenInfo.new(if currentState then 0.16 else 0.32), {
		LowGain = v3,
		MidGain = v3,
		HighGain = v3,
	})
	tween:Play()
end
LocalPlayer:GetAttributeChangedSignal("StoryVoiceVolume"):Connect(mix)

function StoryAudio.click()
	local now = os.clock()
	if currentState or now - lastTime < 0.066 then
		return
	end
	lastTime = now
	local storyTypewriter = storyTypewriters[v]
	if not storyTypewriter then
		storyTypewriter = Instance.new("Sound")
		storyTypewriter.Name = "StoryTypewriter"
		storyTypewriter.SoundId = DialogueDefaults.ClickSound
		storyTypewriter.Volume = 0.12
		storyTypewriter.Parent = SoundService
		storyTypewriters[v] = storyTypewriter
	end
	v = v % 3 + 1
	storyTypewriter.TimePosition = 0
	storyTypewriter:Play()
end

function StoryAudio.stop(flag)
	for _, storyTypewriter in storyTypewriters do
		storyTypewriter:Stop()
	end
	if currentState then
		local previousState = currentState
		currentState = nil
		previousState.Ended:Disconnect()
		if previousState.Detach then
			previousState.Detach()
		end
		previousState.Wire:Destroy()
		previousState.Player:Stop()
		mix()
	end
	if flag then
		for k, instance in valuesByKey do
			if not endTimes[k] then
				instance:Destroy()
				valuesByKey[k] = nil
			end
		end
	end
end

local function loadPlayer(player) -- 3 equivalent calls inferred from this helper
	local storyVoice = Instance.new("AudioPlayer")
	storyVoice.Name = "StoryVoice"
	storyVoice.AutoLoad = true
	storyVoice.Asset = "rbxassetid://" .. player
	storyVoice.Parent = SoundService
	return storyVoice
end

function StoryAudio.retain(items)
	for _, item in items do
		local assetId = item.AssetId
		valuesByKey[assetId] = valuesByKey[assetId] or loadPlayer(assetId) -- inferred equivalent call
		endTimes[assetId] = item.EndTime
	end
end

function StoryAudio.pending()
	local sounds = {}
	for k, endTime in endTimes do
		local sound = valuesByKey[k]
		if not sound.IsReady or endTime > sound.TimeLength + 0.05 then
			table.insert(sounds, sound)
		end
	end
	return sounds
end

function StoryAudio.release()
	for k in endTimes do
		local instance = valuesByKey[k]
		if currentState and currentState.Player == instance then
			StoryAudio.stop(false)
		end
		instance:Destroy()
		valuesByKey[k] = nil
	end
	table.clear(endTimes)
end

function StoryAudio.prepare(p, list)
	local assetIdSet = {}
	local function load(p) -- 2 equivalent calls inferred from this helper
		if not p or p.AssetId <= 0 then
			return
		end
		local assetId = p.AssetId
		assetIdSet[assetId] = true
		if valuesByKey[assetId] then
			return
		end
		valuesByKey[assetId] = loadPlayer(assetId) -- inferred equivalent call
	end
	load(p) -- inferred equivalent call
	if list then
		for i = 1, math.min(2, #list) do
			load(list[i]) -- inferred equivalent call
		end
	end
	for k, instance in valuesByKey do
		if not (endTimes[k] or assetIdSet[k] or currentState and currentState.Player == instance) then
			instance:Destroy()
			valuesByKey[k] = nil
		end
	end
end

local function spatial(state, parent): boolean
	local currentCamera = workspace.CurrentCamera
	if not currentCamera or not parent:IsDescendantOf(workspace) then
		return false
	end
	local distance = (currentCamera.CFrame.Position - parent.Position).Magnitude
	if distance > 120 then
		return false
	end
	local audioEmitter = Instance.new("AudioEmitter")
	local audioListener = Instance.new("AudioListener")
	local wire = Instance.new("Wire")
	local ancestryChangedConnection, currentCameraChangedConnection
	function state.Detach()
		state.Detach = nil
		if ancestryChangedConnection then
			ancestryChangedConnection:Disconnect()
		end
		if currentCameraChangedConnection then
			currentCameraChangedConnection:Disconnect()
		end
		state.Wire.TargetInstance = audioDeviceOutput
		wire:Destroy()
		audioEmitter:Destroy()
		audioListener:Destroy()
	end
	audioEmitter.AudioInteractionGroup = "StorySpeech"
	audioListener.AudioInteractionGroup = "StorySpeech"
	audioEmitter:SetDistanceAttenuation(
		if state.Ambient then { [0] = 1, [25] = 1, [70] = 0.75, [120] = 0 } else {
			[0] = 1,
			[30] = 1,
			[120] = 0.88,
			[10000] = 0.88,
		}
	)
	audioEmitter.Parent = parent
	audioListener.Parent = currentCamera
	local targetInstance = audioDeviceOutput
	wire.SourceInstance = audioListener
	wire.TargetInstance = targetInstance
	wire.Parent = audioListener
	state.Wire.TargetInstance = audioEmitter
	local function detach() -- 1 equivalent call inferred from this helper
		if currentState ~= state or not state.Detach then
			return
		end
		if state.Ambient then
			StoryAudio.stop(false)
		else
			state.Detach()
		end
	end
	ancestryChangedConnection = parent.AncestryChanged:Connect(function()
		if not parent:IsDescendantOf(workspace) then
			detach() -- inferred equivalent call
		end
	end)
	currentCameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(detach)
	return true
end

local function play(object, data, p, p2, ambient): boolean
	if not object or not object.IsReady or data.Duration <= p then
		return false
	end
	if not ambient then
		StoryAudio.stop(false)
		if not p2 and data.Source and StoryAudio.locate then
			p2 = StoryAudio.locate(data.Source)
		end
	end
	if not audioDeviceOutput then
		audioDeviceOutput = Instance.new("AudioDeviceOutput")
		audioDeviceOutput.Player = LocalPlayer
		audioDeviceOutput.Parent = SoundService
	end
	local wire = Instance.new("Wire")
	local targetInstance = audioDeviceOutput
	wire.SourceInstance = object
	wire.TargetInstance = targetInstance
	wire.Parent = object
	if data.Telephone and not pcall(telephone, wire, object) then
		wire:ClearAllChildren()
	end
	local state = { Player = object, Wire = wire, Ambient = ambient }
	if p2 then
		local success, result = pcall(spatial, state, p2)
		if not success or not result then
			if state.Detach then
				state.Detach()
			end
			if ambient then
				wire:Destroy()
				return false
			end
		end
	end
	state.Ended = object.Ended:Connect(function()
		if currentState == state then
			StoryAudio.stop(false)
		end
	end)
	currentState = state
	object.PlaybackRegion = NumberRange.new(data.Offset, data.Offset + data.Duration)
	object.TimePosition = data.Offset + p
	mix()
	object:Play()
	return true
end

function StoryAudio.start(data, p, p2)
	local sound = valuesByKey[data.AssetId]
	if endTimes[data.AssetId] and sound.TimeLength + 0.05 < data.Offset + data.Duration then
		return false
	end
	return play(sound, data, p, p2, false)
end

function StoryAudio.focus(p)
	v2 = p
	if p and currentState and currentState.Ambient then
		StoryAudio.stop(false)
	end
end

function StoryAudio.combatBank(p: number?)
	if player and player.Asset == "rbxassetid://" .. tostring(p) then
		return
	end
	if currentState and currentState.Ambient then
		StoryAudio.stop(false)
	end
	if player then
		player:Destroy()
	end
	player = if p and p > 0 then loadPlayer(p) else nil -- inferred equivalent call
end

function StoryAudio.bark(data, p): boolean
	if v2 or currentState or not p or not player then
		return false
	end
	if not play(player, data, 0, p, true) then
		return false
	end
	local thisState = currentState
	task.delay(data.Duration, function()
		if currentState == thisState then
			StoryAudio.stop(false)
		end
	end)
	return true
end

function StoryAudio.position(value, p)
	if not currentState then
		return p
	end
	if value.Duration <= p then
		StoryAudio.stop(false)
		return p
	end
	local difference = currentState.Player.TimePosition - value.Offset
	if math.abs(difference - p) > 0.18 then
		currentState.Player.TimePosition = value.Offset + p
		return p
	end
	return difference
end

return StoryAudio