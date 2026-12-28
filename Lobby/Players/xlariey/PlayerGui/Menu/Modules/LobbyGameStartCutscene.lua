local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local LobbyGameStartCutsceneConfig = require(script.Parent:WaitForChild("LobbyGameStartCutsceneConfig"))

local common = ReplicatedStorage:WaitForChild("common")
local HUDService = require(common:WaitForChild("HUDService"))
local Settings = require(common:WaitForChild("Settings"))
local controllers = common:WaitForChild("ZS_Framework"):WaitForChild("Modules"):WaitForChild("Controllers")
local cameraController = controllers:WaitForChild("CameraController")
local module = require(cameraController)
local CameraShaker = require(cameraController:WaitForChild("CameraUtils"):WaitForChild("CameraShaker"))
local CutsceneController = require(controllers:WaitForChild("CutsceneController"))
local HUDController = require(controllers:WaitForChild("HUDController"))
local LocalPlayerController = require(controllers:WaitForChild("LocalPlayerController"))
local net = common:WaitForChild("Remotes"):WaitForChild("Net")

local LobbyGameStartCutscene = {}

local contextsByLaunchId = {}
local currentContext
local kinds = {}

local function getTeleportPresenter()
	local zsTeleport = game:GetService("ReplicatedFirst"):FindFirstChild("ZSTeleport")
	local teleportPresenter = zsTeleport and zsTeleport:FindFirstChild("TeleportPresenter")
	if not teleportPresenter or not teleportPresenter:IsA("ModuleScript") then
		return nil
	end
	local success, result = pcall(require, teleportPresenter)
	return success and result or nil
end

local function armDeploy(p)
	local teleportPresenter = getTeleportPresenter()
	if not teleportPresenter or not teleportPresenter.IsEnabled() then
		return
	end
	local entry = require(common:WaitForChild("StoryData"))[p.storyId]
	local chapter = entry and entry.Chapters and entry.Chapters[p.chapter]
	teleportPresenter.Arm("Deploy", {
		image = chapter and chapter.Thumb or entry and entry.Thumb,
		destMode = "Story",
		destinationName = chapter and chapter.Name,
	})
end

local function newAnimation(name, animationId) -- 6 equivalent calls inferred from this helper
	local animation = Instance.new("Animation")
	animation.Name = name
	animation.AnimationId = animationId
	return animation
end

local v = {
	Person1TwoPlayers = newAnimation("Person1TwoPlayers", LobbyGameStartCutsceneConfig.Animations.Person1TwoPlayers), -- inferred equivalent call
	Person1ThreeOrMore = newAnimation("Person1ThreeOrMore", LobbyGameStartCutsceneConfig.Animations.Person1ThreeOrMore), -- inferred equivalent call
	Person2 = newAnimation("Person2", LobbyGameStartCutsceneConfig.Animations.Person2), -- inferred equivalent call
	Person3 = newAnimation("Person3", LobbyGameStartCutsceneConfig.Animations.Person3), -- inferred equivalent call
	Helicopter = newAnimation("HelicopterFlyAway", LobbyGameStartCutsceneConfig.Animations.Helicopter), -- inferred equivalent call
	SeatedIdles = {},
}

for i, seatedIdle in ipairs(LobbyGameStartCutsceneConfig.Animations.SeatedIdles) do
	v.SeatedIdles[i] = newAnimation("SeatedIdle" .. tostring(i), seatedIdle) -- inferred equivalent call
end

local sounds = {}
for k, soundId in pairs(LobbyGameStartCutsceneConfig.Sounds) do
	local sound = Instance.new("Sound")
	sound.Name = "Preload" .. k
	sound.SoundId = soundId
	sounds[k] = sound
end

local v2 = {
	spectator = {
		v.Helicopter,
		sounds.TurnOn,
		sounds.StartupFollowup,
		sounds.Engine,
		sounds.Exterior,
		sounds.FlybyPass,
	},
	solo = {
		v.Helicopter,
		sounds.TurnOn,
		sounds.StartupFollowup,
		sounds.Engine,
		sounds.Interior,
		sounds.Exterior,
		sounds.FlybyPass,
	},
	twoPlayers = {
		v.Helicopter,
		v.Person1TwoPlayers,
		v.Person2,
		sounds.TurnOn,
		sounds.StartupFollowup,
		sounds.Engine,
		sounds.Interior,
		sounds.Exterior,
		sounds.FlybyPass,
	},
	threeOrMore = {
		v.Helicopter,
		v.Person1ThreeOrMore,
		v.Person2,
		v.Person3,
		sounds.TurnOn,
		sounds.StartupFollowup,
		sounds.Engine,
		sounds.Interior,
		sounds.Exterior,
		sounds.FlybyPass,
	},
}

for _, seatedIdle in ipairs(v.SeatedIdles) do
	table.insert(v2.solo, seatedIdle)
end

local function preloadCutsceneAssets(key)
	local kind = kinds[key]
	if kind == "complete" then
		return
	end
	if kind == "loading" then
		while kinds[key] == "loading" do
			task.wait()
		end
		return
	end

	kinds[key] = "loading"
	local success, result = pcall(function()
		ContentProvider:PreloadAsync(v2[key])
	end)
	if not success then
		warn("[LobbyGameStartCutscene] asset preload failed:", result)
	end
	kinds[key] = "complete"
end

local function isActive(p) -- 23 equivalent calls inferred from this helper
	return p and not p.cancelled and contextsByLaunchId[p.launchId] == p
end

local function addConnection(p, connection) -- 4 equivalent calls inferred from this helper
	table.insert(p.connections, connection)
	return connection
end

local function disconnectConnections(state)
	for _, connection in ipairs(state.connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	table.clear(state.connections)
end

local function addTrack(state, track) -- 1 equivalent call inferred from this helper
	table.insert(state.tracks, track)
	return track
end

local function addTween(state, tween) -- 2 equivalent calls inferred from this helper
	table.insert(state.tweens, tween)
	tween:Play()
	return tween
end

local function fadeToBlack(fadeTime) -- 2 equivalent calls inferred from this helper
	pcall(function()
		HUDService:ShowElement("Fade", nil, fadeTime)
	end)
end

local function fadeFromBlack(fadeTime) -- 2 equivalent calls inferred from this helper
	pcall(function()
		HUDService:HideElement("Fade", nil, fadeTime)
	end)
end

local function ensureCamera()
	local currentCamera = Workspace.CurrentCamera
	local count = 0
	while not currentCamera and count < 120 do
		task.wait()
		currentCamera = Workspace.CurrentCamera
		count += 1
	end
	return currentCamera
end

local function getLobbyMusic() -- 1 equivalent call inferred from this helper
	local parent = script.Parent.Parent
	local resources = parent and parent:FindFirstChild("Resources")
	local ost = resources and resources:FindFirstChild("OST")
	if ost and ost:IsA("Sound") then
		return ost
	end
	return nil
end

local function captureParticipantUI(context)
	context.screenGuiState = {}
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		for _, screenGui in ipairs(playerGui:GetChildren()) do
			if screenGui:IsA("ScreenGui") and screenGui.Name ~= "SettingsGui" then
				context.screenGuiState[screenGui] = screenGui.Enabled
			end
		end
	end

	context.coreGuiState = {}
	for _, enumItem in ipairs(Enum.CoreGuiType:GetEnumItems()) do
		if enumItem ~= Enum.CoreGuiType.All then
			local success, result = pcall(function()
				return StarterGui:GetCoreGuiEnabled(enumItem)
			end)
			if success then
				context.coreGuiState[enumItem] = result
			end
		end
	end
	local success, result = pcall(function()
		return StarterGui:GetCore("TopbarEnabled")
	end)
	if success then
		context.topbarEnabled = result
	end
end

local function setLobbyBlurSuppressed(lobbyBlurSuppressed) -- 1 equivalent call inferred from this helper
	local lobbyMenuAmbience = script.Parent:FindFirstChild("LobbyMenuAmbience")
	if lobbyMenuAmbience and Lighting:FindFirstChild("LobbyMenuBlur") then
		pcall(function()
			require(lobbyMenuAmbience).SetSuppressed("LobbyGameStartCutscene", lobbyBlurSuppressed)
		end)
	end
	if not lobbyBlurSuppressed then
		return
	end

	for _, child in ipairs(Lighting:GetChildren()) do
		if (child:IsA("BlurEffect") or child:IsA("DepthOfFieldEffect")) and child.Name ~= "LobbyMenuBlur" then
			child.Enabled = false
		end
	end
end

local function hideParticipantUI(context)
	Settings.SetSuppressed("LobbyGameStartCutscene", true)
	for k in pairs(context.screenGuiState or {}) do
		if k.Parent and k.Name ~= "Fade" then
			k.Enabled = false
		end
	end
	pcall(function()
		StarterGui:SetCore("TopbarEnabled", false)
	end)
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)
end

local function muteLobbyMusic(context)
	local lobbyMusic = getLobbyMusic() -- inferred equivalent call
	if not lobbyMusic then
		return
	end
	context.musicState = {
		sound = lobbyMusic,
		volume = lobbyMusic.Volume,
		playbackSpeed = lobbyMusic.PlaybackSpeed,
		playing = lobbyMusic.Playing,
	}

	addTween(context, TweenService:Create( -- inferred equivalent call
		lobbyMusic,
		TweenInfo.new(0.35, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ Volume = 0, PlaybackSpeed = 0 }
	))
end

local function stopCameraShake(state, p) -- 4 equivalent calls inferred from this helper
	local activeCameraShake = state.activeCameraShake
	if activeCameraShake then
		activeCameraShake:StartFadeOut(p or state.activeCameraShakeFadeOut or 0)
	end
	state.activeCameraShake = nil
	state.activeCameraShakeFadeOut = nil
end

local function startCameraShake(state, data) -- 3 equivalent calls inferred from this helper
	if state.role ~= "participant" or not state.cameraShaker or not data then
		return
	end
	stopCameraShake(state) -- inferred equivalent call
	state.activeCameraShake = state.cameraShaker:StartShake(
		data.Magnitude,
		data.Roughness,
		data.FadeIn,
		data.PositionInfluence,
		data.RotationInfluence
	)
	state.activeCameraShakeFadeOut = data.FadeOut
end

local function enableParticipantLock(context)
	local camera = ensureCamera()
	if camera then
		context.cameraState = {
			cameraType = camera.CameraType,
			cameraSubject = camera.CameraSubject,
			cframe = camera.CFrame,
			fieldOfView = camera.FieldOfView,
		}
	end
	context.controllerState = {
		cameraEnabled = module.Enabled,
		hudVisible = HUDController.IsVisible,
		movementEnabled = LocalPlayerController.MovementEnabled,
	}

	captureParticipantUI(context)
	fadeToBlack(LobbyGameStartCutsceneConfig.InitialFadeTime) -- inferred equivalent call
	muteLobbyMusic(context)
	pcall(function()
		CutsceneController:SetCutsceneEnabled(true)
	end)

	context.renderStepName = "LobbyMarauderCutscene_" .. context.launchId
	context.cameraShaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, context.renderStepName .. "_Shake")
	RunService:BindToRenderStep(context.renderStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not isActive(context) or not context.cameraTarget or not context.cameraTarget.Parent then -- inferred equivalent call
			return
		end
		local currentCamera = Workspace.CurrentCamera
		if currentCamera then
			local v = context.cameraShaker and context.cameraShaker:Update(dt) or CFrame.new()
			currentCamera.CameraType = Enum.CameraType.Scriptable
			currentCamera.CameraSubject = nil
			currentCamera.CFrame = context.cameraTarget.CFrame * v
		end
	end)
end

local function setCameraTarget(state, cameraTarget) -- 2 equivalent calls inferred from this helper
	state.cameraTarget = cameraTarget
	local currentCamera = Workspace.CurrentCamera
	if currentCamera and cameraTarget and cameraTarget.Parent then
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CameraSubject = nil
		currentCamera.CFrame = cameraTarget.CFrame
	end
end

local function restoreLobbyMusic(data)
	local musicState = data.musicState
	local sound = musicState and musicState.sound
	if sound and sound.Parent then
		if musicState.playing and not sound.Playing then
			sound:Play()
		end
		local tween = TweenService:Create(sound, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {
			Volume = musicState.volume,
			PlaybackSpeed = musicState.playbackSpeed,
		})
		tween:Play()
		if not musicState.playing then
			task.delay(0.5, function()
				if sound.Parent then
					sound:Pause()
				end
			end)
		end
	end
end

local function restoreParticipantUI(options)
	for k, enabled in pairs(options.screenGuiState or {}) do
		if k.Parent then
			k.Enabled = enabled
		end
	end
	for coreGuiType, enabled in pairs(options.coreGuiState or {}) do
		pcall(function()
			StarterGui:SetCoreGuiEnabled(coreGuiType, enabled)
		end)
	end
	if options.topbarEnabled ~= nil then
		pcall(function()
			StarterGui:SetCore("TopbarEnabled", options.topbarEnabled)
		end)
	end
	Settings.SetSuppressed("LobbyGameStartCutscene", false)
end

local function restoreParticipantControls(data)
	if data.renderStepName then
		RunService:UnbindFromRenderStep(data.renderStepName)
	end
	pcall(function()
		CutsceneController:SetCutsceneEnabled(false)
	end)
	local controllerState = data.controllerState
	if controllerState then
		pcall(function()
			module:SetEnabled(controllerState.cameraEnabled)
		end)
		pcall(function()
			HUDController:SetVisible(controllerState.hudVisible)
		end)
		pcall(function()
			LocalPlayerController:SetMovementEnabled(controllerState.movementEnabled)
		end)
	end
	restoreParticipantUI(data)
	setLobbyBlurSuppressed(false) -- inferred equivalent call

	local currentCamera = Workspace.CurrentCamera
	local cameraState = data.cameraState
	if currentCamera and cameraState then
		local cameraSubject = cameraState.cameraSubject
		if not cameraSubject or not cameraSubject.Parent then
			local character = LocalPlayer.Character
			cameraSubject = character and character:FindFirstChildOfClass("Humanoid")
		end
		currentCamera.CameraType = cameraState.cameraType or Enum.CameraType.Custom
		currentCamera.CameraSubject = cameraSubject
		currentCamera.CFrame = cameraState.cframe
		currentCamera.FieldOfView = cameraState.fieldOfView
	end

	restoreLobbyMusic(data)
	fadeFromBlack(LobbyGameStartCutsceneConfig.FinalFadeTime) -- inferred equivalent call
end

local function getAnimator(instance)
	if not instance then
		return nil
	end

	local instance2
	if instance:IsA("Humanoid") or instance:IsA("AnimationController") then
		instance2 = instance
	else
		instance2 = instance:FindFirstChildWhichIsA("Humanoid", true)
			or instance:FindFirstChildWhichIsA("AnimationController", true)
	end

	if not instance2 then
		return nil
	end
	local animator = instance2:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = instance2
	end
	return animator
end

local function loadTrack(state, instance, animation)
	local animator = getAnimator(instance)
	if not animator then
		return nil
	end
	local success, result = pcall(function()
		return animator:LoadAnimation(animation)
	end)
	if not success or not result then
		warn("[LobbyGameStartCutscene] could not load", animation.Name)
		return nil
	end
	result.Priority = Enum.AnimationPriority.Action
	result.Looped = false
	return addTrack(state, result) -- inferred equivalent call
end

local function resolveSlot(slotId)
	if type(slotId) ~= "number" then
		return nil
	end
	local marauders = Workspace:FindFirstChild("Marauders")
	local childName = string.format("Marauder%02d", slotId)
	local model = marauders and marauders:FindFirstChild(childName)
	if marauders and not model and Workspace.StreamingEnabled then
		model = marauders:WaitForChild(childName, LobbyGameStartCutsceneConfig.SlotStreamWait)
	end
	if model and model:IsA("Model") then
		return model
	end
	return nil
end

local function snapshotSlot(state)
	if not state.slot or state.slotSnapshot then
		return
	end
	local slotSnapshot = {
		pivot = state.slot:GetPivot(),
		motors = {},
	}
	for _, motor6D in ipairs(state.slot:GetDescendants()) do
		if motor6D:IsA("Motor6D") then
			slotSnapshot.motors[motor6D] = motor6D.Transform
		end
	end
	state.slotSnapshot = slotSnapshot
end

local function restoreSlot(state)
	local slot = state.slot
	local slotSnapshot = state.slotSnapshot
	if not slot or not slot.Parent or not slotSnapshot then
		return
	end
	for k, transform in pairs(slotSnapshot.motors) do
		if k.Parent then
			pcall(function()
				k.Transform = transform
			end)
		end
	end
	pcall(function()
		slot:PivotTo(slotSnapshot.pivot)
	end)
end

local function stripTags(instance)
	for _, tag in ipairs(CollectionService:GetTags(instance)) do
		CollectionService:RemoveTag(instance, tag)
	end
end

local function cloneCharacter(character, childName, parent, model, part)
	if not character or not model then
		return nil
	end
	local archivable = character.Archivable
	character.Archivable = true
	local success, result = pcall(function()
		return character:Clone()
	end)
	character.Archivable = archivable
	if not success or not result then
		return nil
	end

	result.Name = childName .. "Avatar"
	stripTags(result)
	for _, descendant in ipairs(result:GetDescendants()) do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy()
		else
			stripTags(descendant)
			if descendant:IsA("BasePart") then
				descendant.Anchored = false
				descendant.CanCollide = false
				descendant.CanTouch = false
				descendant.CanQuery = false
				descendant.Massless = true
			end
		end
	end

	local humanoid = result:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.AutoRotate = false
		humanoid.PlatformStand = true
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	local humanoidRootPart = result:FindFirstChild("HumanoidRootPart") or result.PrimaryPart
	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		result.PrimaryPart = humanoidRootPart
	end

	result.Parent = parent
	pcall(function()
		result:PivotTo(model:GetPivot())
	end)
	if humanoidRootPart and humanoidRootPart:IsA("BasePart") and part and part:IsA("BasePart") then
		local helicopterAttachment = Instance.new("WeldConstraint")
		helicopterAttachment.Name = "HelicopterAttachment"
		helicopterAttachment.Part0 = part
		helicopterAttachment.Part1 = humanoidRootPart
		helicopterAttachment.Parent = humanoidRootPart
	elseif humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		humanoidRootPart.Anchored = true
	end
	return result
end

local function hideFirstPersonHead(localAvatar)
	if not localAvatar then
		return
	end

	local partSet = {}
	local parts = {}
	local function addHiddenPart(part) -- 5 equivalent calls inferred from this helper
		if part and part:IsA("BasePart") and localAvatar:IsAncestorOf(part) and not partSet[part] then
			partSet[part] = true
			table.insert(parts, part)
		end
	end

	local head = localAvatar:FindFirstChild("Head", true)
	if head and head:IsA("BasePart") then
		addHiddenPart(head) -- inferred equivalent call
		for _, descendant in ipairs(head:GetDescendants()) do
			addHiddenPart(descendant) -- inferred equivalent call
		end
	end

	for _, accoutrement in ipairs(localAvatar:GetDescendants()) do
		if accoutrement:IsA("Accoutrement") then
			for _, descendant in ipairs(accoutrement:GetDescendants()) do
				addHiddenPart(descendant) -- inferred equivalent call
			end
		end
	end

	local list = {}
	for _, descendant in ipairs(localAvatar:GetDescendants()) do
		local part
		local part2
		if descendant:IsA("RigidConstraint") then
			local attachment0 = descendant.Attachment0
			local attachment1 = descendant.Attachment1
			part = attachment0 and attachment0:FindFirstAncestorWhichIsA("BasePart")
			part2 = attachment1 and attachment1:FindFirstAncestorWhichIsA("BasePart")
		elseif
			descendant:IsA("Weld") and not descendant:IsA("AccessoryWeld")
			or descendant:IsA("WeldConstraint")
			or descendant:IsA("ManualWeld")
			or descendant:IsA("Snap")
		then
			part = descendant.Part0
			part2 = descendant.Part1
		end
		if
			part
			and part:IsA("BasePart")
			and localAvatar:IsAncestorOf(part)
			and part2
			and part2:IsA("BasePart")
			and localAvatar:IsAncestorOf(part2)
		then
			table.insert(list, { part, part2 })
		end
	end

	local i = 1
	while i <= #parts do
		local part = parts[i]
		i += 1
		for _, item in ipairs(list) do
			if item[1] == part then
				addHiddenPart(item[2]) -- inferred equivalent call
			elseif item[2] == part then
				addHiddenPart(item[1]) -- inferred equivalent call
			end
		end
	end

	for instance in pairs(partSet) do
		instance.Transparency = 1
		instance.LocalTransparencyModifier = 1
		for _, descendant in ipairs(instance:GetDescendants()) do
			if descendant:IsA("Decal") or descendant:IsA("Texture") then
				descendant.Transparency = 1
			elseif
				descendant:IsA("ParticleEmitter")
				or descendant:IsA("Beam")
				or descendant:IsA("Trail")
				or descendant:IsA("Fire")
				or descendant:IsA("Smoke")
				or descendant:IsA("Sparkles")
				or descendant:IsA("BillboardGui")
				or descendant:IsA("SurfaceGui")
			then
				descendant.Enabled = false
			end
		end
	end
end

local function hashSeed(text) -- 2 equivalent calls inferred from this helper
	local v = 0
	for i = 1, #text do
		v = (v * 31 + string.byte(text, i)) % 2147483647
	end
	return v
end

local function getPassengerEntries(p)
	local participants = type(p.participants) == "table" and p.participants or {}
	local foundParticipant
	local participants2 = {}
	for _, participant in ipairs(participants) do
		if type(participant) == "table" and tonumber(participant.userId) == LocalPlayer.UserId then
			foundParticipant = participant
		elseif type(participant) == "table" and tonumber(participant.userId) then
			table.insert(participants2, participant)
		end
	end
	local foundParticipant2 = foundParticipant or { userId = LocalPlayer.UserId, name = LocalPlayer.Name }

	local participant = participants2[1]
	local participant2
	if #participants2 >= 2 then
		local random = Random.new(hashSeed(p.launchId .. ":third")) -- inferred equivalent call
		participant2 = participants2[random:NextInteger(2, #participants2)]
	end
	return foundParticipant2, participant, participant2
end

local function cloneEntryIntoRole(context, p, childName)
	if not p or not context.slot then
		return nil
	end
	local model = context.slot:FindFirstChild(childName)
	if not model or not model:IsA("Model") then
		return nil
	end
	local player = Players:GetPlayerByUserId(tonumber(p.userId))
	return cloneCharacter(player and player.Character, childName, context.avatarFolder, model, context.heliBody)
end

local function createSound(state, key, soundId, volume, looped, rollOffMinDistance, rollOffMaxDistance): Instance?
	local rotorPart = state.rotorPart
	if not rotorPart then
		return nil
	end
	local sound = Instance.new("Sound")
	sound.Name = "Cutscene" .. key
	sound.SoundId = soundId
	sound.Volume = volume
	sound.Looped = looped
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = rollOffMinDistance
	sound.RollOffMaxDistance = rollOffMaxDistance
	local primary = SoundService:FindFirstChild("Primary")
	if primary and primary:IsA("SoundGroup") then
		sound.SoundGroup = primary
	end
	sound.Parent = rotorPart
	state.sounds[key] = sound
	return sound
end

local function createGlobalSound(state, key, soundId, volume, looped) -- 1 equivalent call inferred from this helper
	local sound = Instance.new("Sound")
	sound.Name = "Cutscene" .. key
	sound.SoundId = soundId
	sound.Volume = volume
	sound.Looped = looped
	local primary = SoundService:FindFirstChild("Primary")
	if primary and primary:IsA("SoundGroup") then
		sound.SoundGroup = primary
	end
	sound.Parent = SoundService
	state.sounds[key] = sound
	return sound
end

local function tweenVolume(state, instance, volume, duration)
	if not instance or not instance.Parent then
		return nil
	end

	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ Volume = volume }
	)
	addTween(state, tween) -- inferred equivalent call
	return tween
end

local function startPreludeAudio(state)
	if state.audioStarted or not state.rotorPart then
		return
	end
	state.audioStarted = true
	local audio = LobbyGameStartCutsceneConfig.Audio
	local sound = createSound(
		state,
		"TurnOn",
		LobbyGameStartCutsceneConfig.Sounds.TurnOn,
		audio.TurnOnVolume,
		false,
		audio.InteriorMinDistance,
		audio.InteriorMaxDistance
	)
	local sound2 = createSound(
		state,
		"StartupFollowup",
		LobbyGameStartCutsceneConfig.Sounds.StartupFollowup,
		audio.StartupFollowupVolume,
		false,
		audio.InteriorMinDistance,
		audio.InteriorMaxDistance
	)
	local sound3 = createSound(
		state,
		"Engine",
		LobbyGameStartCutsceneConfig.Sounds.Engine,
		0,
		true,
		audio.InteriorMinDistance,
		audio.InteriorMaxDistance
	)
	if sound then
		sound:Play()
	end
	task.delay(audio.StartupFollowupDelay, function()
		if isActive(state) and sound2 and sound2.Parent then -- inferred equivalent call
			sound2:Play()
		end
	end)
	if state.role == "participant" then
		local sound4 = createSound(
			state,
			"Interior",
			LobbyGameStartCutsceneConfig.Sounds.Interior,
			0,
			true,
			audio.InteriorMinDistance,
			audio.InteriorMaxDistance
		)
		if sound4 then
			sound4:Play()
			tweenVolume(state, sound4, audio.InteriorVolume, audio.InteriorFadeIn)
		end
	end
	task.delay(audio.EngineDelay, function()
		if isActive(state) and sound3 and sound3.Parent then -- inferred equivalent call
			sound3:Play()
			tweenVolume(state, sound3, audio.EngineVolume, audio.EngineFadeIn)
		end
	end)
end

local function finishFlightVisuals(state)
	if state.flightVisualsFinished then
		return
	end
	state.flightVisualsFinished = true
	stopCameraShake(state, 0) -- inferred equivalent call
	state.cameraShaker = nil

	for _, tween in ipairs(state.tweens) do
		pcall(function()
			tween:Cancel()
			tween:Destroy()
		end)
	end
	table.clear(state.tweens)
	for _, track in ipairs(state.tracks) do
		pcall(function()
			track:Stop(0)
			track:Destroy()
		end)
	end
	table.clear(state.tracks)
	for k, sound in pairs(state.sounds) do
		if k ~= "FlybyPass" or not state.keepFlybyPassUntilEnded or not sound.Playing then
			pcall(function()
				sound:Stop()
				sound:Destroy()
			end)
		end
	end
	table.clear(state.sounds)
	if state.avatarFolder then
		state.avatarFolder:Destroy()
		state.avatarFolder = nil
	end
	restoreSlot(state)
end

local function destroyContext(state, flag) -- 7 equivalent calls inferred from this helper
	if not state or state.destroyed then
		return
	end
	state.destroyed = true
	state.cancelled = true
	disconnectConnections(state)
	finishFlightVisuals(state)
	contextsByLaunchId[state.launchId] = nil
	if currentContext == state then
		currentContext = nil
		if flag then
			restoreParticipantControls(state)
		end
	end
end

local function sendReady(context)
	if context.role ~= "participant" or context.readySent or not isActive(context) then -- inferred equivalent call
		return
	end
	context.readySent = true
	net:FireServer("CutsceneReady", { launchId = context.launchId })
end

local function sendComplete(state)
	if state.role ~= "participant" or state.completeSent or not isActive(state) then -- inferred equivalent call
		return
	end
	state.completeSent = true
	net:FireServer("CutsceneComplete", { launchId = state.launchId })
	if RunService:IsStudio() then
		local sum = (state.startAt or Workspace:GetServerTimeNow())
			+ LobbyGameStartCutsceneConfig.HelicopterDuration
			+ LobbyGameStartCutsceneConfig.SlotReleasePadding
		local duration = math.max(LobbyGameStartCutsceneConfig.StudioBlackHoldTime, sum - Workspace:GetServerTimeNow())
		task.delay(duration, function()
			if isActive(state) then -- inferred equivalent call
				destroyContext(state, true) -- inferred equivalent call
			end
		end)
	end
end

local function beginExteriorAudioTransition(state)
	if state.exteriorTransitionApplied or not isActive(state) then -- inferred equivalent call
		return
	end
	state.exteriorTransitionApplied = true

	local audio = LobbyGameStartCutsceneConfig.Audio
	local now = Workspace:GetServerTimeNow()
	local sum = (state.startAt or now) + LobbyGameStartCutsceneConfig.SwitchCamTime
	local timeLeft = math.max(0, sum - now)
	local duration = math.min(audio.InteriorFadeOut, timeLeft)
	for _, key in ipairs({ "TurnOn", "StartupFollowup", "Engine", "Interior" }) do
		local sound = state.sounds[key]
		if sound and sound.Parent then
			if duration > 0 then
				tweenVolume(state, sound, 0, duration)
			else
				sound.Volume = 0
			end
		end
	end

	local exterior = state.sounds.Exterior
	if not exterior then
		exterior = createSound(
			state,
			"Exterior",
			LobbyGameStartCutsceneConfig.Sounds.Exterior,
			0,
			true,
			audio.ExteriorMinDistance,
			audio.ExteriorMaxDistance
		)
	end
	if exterior then
		exterior:Play()
		local duration2 = math.min(audio.ExteriorFadeIn, timeLeft)
		if duration2 > 0 then
			tweenVolume(state, exterior, audio.ExteriorVolume, duration2)
		else
			exterior.Volume = audio.ExteriorVolume
		end
	end
end

local function applySwitchCam(state)
	if state.switchCamApplied or not isActive(state) then -- inferred equivalent call
		return
	end
	state.switchCamApplied = true
	beginExteriorAudioTransition(state)
	if state.role == "participant" and state.heli then
		stopCameraShake(state, LobbyGameStartCutsceneConfig.CameraShake.SwitchFadeOut) -- inferred equivalent call
		local camera = state.heli:FindFirstChild("Camera")
		if camera and camera:IsA("BasePart") then
			setCameraTarget(state, camera) -- inferred equivalent call
		end
	end

	local audio = LobbyGameStartCutsceneConfig.Audio

	local sound = if state.role == "participant"
		then createGlobalSound( -- inferred equivalent call
			state,
			"FlybyPass",
			LobbyGameStartCutsceneConfig.Sounds.FlybyPass,
			audio.FlybyPassVolume,
			false
		)
		else createSound(
			state,
			"FlybyPass",
			LobbyGameStartCutsceneConfig.Sounds.FlybyPass,
			audio.FlybyPassVolume,
			false,
			audio.ExteriorMinDistance,
			audio.ExteriorMaxDistance
		)

	if sound then
		local endedConnection
		endedConnection = sound.Ended:Connect(function()
			endedConnection:Disconnect()
			sound:Destroy()
		end)
		sound:Play()
	end
end

local function applyFade(state)
	if state.fadeApplied or not isActive(state) then -- inferred equivalent call
		return
	end
	state.fadeApplied = true
	state.keepFlybyPassUntilEnded = true
	tweenVolume(state, state.sounds.Exterior, 0, LobbyGameStartCutsceneConfig.Audio.ExteriorFadeOut)

	if state.role == "participant" then
		startCameraShake(state, LobbyGameStartCutsceneConfig.CameraShake.Flyby) -- inferred equivalent call
		fadeToBlack(LobbyGameStartCutsceneConfig.FinalFadeTime) -- inferred equivalent call
		local teleportPresenter = getTeleportPresenter()
		if teleportPresenter then
			teleportPresenter.Present()
		end
		local sum = (state.startAt or Workspace:GetServerTimeNow()) + LobbyGameStartCutsceneConfig.FadeMarkerTime
		local duration = math.max(0, sum - Workspace:GetServerTimeNow()) + LobbyGameStartCutsceneConfig.FinalFadeTime
		task.delay(duration, function()
			if isActive(state) then -- inferred equivalent call
				stopCameraShake(state, LobbyGameStartCutsceneConfig.CameraShake.Flyby.FadeOut) -- inferred equivalent call
				sendComplete(state)
			end
		end)
	end
end

local function playHelicopterTimeline(data)
	if not isActive(data) then -- inferred equivalent call
		return
	end
	local now = Workspace:GetServerTimeNow()
	local timePosition = math.max(0, now - data.startAt)
	if data.role == "participant" and timePosition < LobbyGameStartCutsceneConfig.SwitchCamTime then
		startCameraShake(data, LobbyGameStartCutsceneConfig.CameraShake.Takeoff) -- inferred equivalent call
	end
	local heliTrack = data.heliTrack
	if heliTrack then
		addConnection(data, heliTrack:GetMarkerReachedSignal("SwitchCam"):Connect(function() -- inferred equivalent call
			task.defer(applySwitchCam, data)
		end))

		addConnection(data, heliTrack:GetMarkerReachedSignal("Fade"):Connect(function() -- inferred equivalent call
			task.defer(applyFade, data)
		end))

		local success, result = pcall(function()
			heliTrack.Looped = false
			heliTrack:Play(0, 1, 1)
			if timePosition > 0 then
				heliTrack.TimePosition = math.min(timePosition, LobbyGameStartCutsceneConfig.HelicopterDuration - 0.01)
			end
		end)
		if not success then
			warn("[LobbyGameStartCutscene] helicopter animation failed:", result)
		end
	end

	local timeDifference = math.max(
		0,
		LobbyGameStartCutsceneConfig.SwitchCamTime - LobbyGameStartCutsceneConfig.Audio.CameraTransitionLeadTime
	)
	if timePosition >= timeDifference then
		beginExteriorAudioTransition(data)
	else
		task.delay(timeDifference - timePosition, function()
			beginExteriorAudioTransition(data)
		end)
	end
	if timePosition >= LobbyGameStartCutsceneConfig.SwitchCamTime then
		applySwitchCam(data)
	else
		task.delay(LobbyGameStartCutsceneConfig.SwitchCamTime - timePosition, function()
			applySwitchCam(data)
		end)
	end
	if timePosition >= LobbyGameStartCutsceneConfig.FadeMarkerTime then
		applyFade(data)
	else
		task.delay(LobbyGameStartCutsceneConfig.FadeMarkerTime - timePosition, function()
			applyFade(data)
		end)
	end

	local timeLeft = math.max(
		0,
		data.startAt
			+ LobbyGameStartCutsceneConfig.HelicopterDuration
			+ LobbyGameStartCutsceneConfig.SlotReleasePadding
			- Workspace:GetServerTimeNow()
	)

	task.delay(timeLeft, function()
		if not isActive(data) then -- inferred equivalent call
			return
		elseif data.role == "spectator" then
			destroyContext(data, false) -- inferred equivalent call
		else
			finishFlightVisuals(data)
		end
	end)
end

local function beginDeparture(context, departurePayload)
	if context.departureStarted or not isActive(context) then -- inferred equivalent call
		return
	end
	context.departureStarted = true
	context.startAt = tonumber(departurePayload.startAt) or Workspace:GetServerTimeNow()
	local timeLeft = math.max(0, context.startAt - Workspace:GetServerTimeNow())
	task.delay(timeLeft, function()
		playHelicopterTimeline(context)
	end)
end

local function waitForPersonTracks(context, tracks, seconds)
	if #tracks == 0 then
		return
	end
	local count = 0
	for _, track in ipairs(tracks) do
		local ended = false

		addConnection(context, track.Ended:Connect(function() -- inferred equivalent call
			if not ended then
				ended = true
				count += 1
			end
		end))
	end

	for _, track in ipairs(tracks) do
		pcall(function()
			track:Play(0, 1, 1)
		end)
	end

	local endTime = os.clock() + seconds
	while isActive(context) and #tracks > count and os.clock() < endTime do -- inferred equivalent call
		task.wait()
	end
	if #tracks > count then
		warn("[LobbyGameStartCutscene] person animation stage reached its fallback timeout")
		for _, track in ipairs(tracks) do
			if track.IsPlaying then
				track:Stop(0.05)
			end
		end
	end
end

local function prepareWorldContext(context): boolean
	context.slot = resolveSlot(context.slotId)
	if not context.slot then
		warn(string.format("[LobbyGameStartCutscene] Marauder slot %s is missing", tostring(context.slotId)))
		return false
	end
	snapshotSlot(context)
	context.heli = context.slot:FindFirstChild("Heli")
	if not context.heli or not context.heli:IsA("Model") then
		warn("[LobbyGameStartCutscene] assigned Marauder has no Heli model")
		return false
	end
	if workspace.StreamingEnabled and context.role == "participant" then
		require(script.Parent.cameraHandler).WarmShot(context.heli:FindFirstChild("Camera"))
	end
	context.heliBody = context.heli:FindFirstChild("Body")
	if context.heliBody and not context.heliBody:IsA("BasePart") then
		context.heliBody = nil
	end
	if not context.heliBody then
		warn("[LobbyGameStartCutscene] assigned Marauder has no Heli.Body passenger attachment")
	end
	context.rotorPart = context.heli:FindFirstChild("RotorMainFront")
	if context.rotorPart and not context.rotorPart:IsA("BasePart") then
		context.rotorPart = nil
	end
	context.heliTrack = loadTrack(context, context.heli, v.Helicopter)
	startPreludeAudio(context)
	return true
end

local function prepareParticipant(context, p)
	task.wait(LobbyGameStartCutsceneConfig.InitialFadeTime)
	if not isActive(context) then -- inferred equivalent call
		return
	end
	hideParticipantUI(context)
	setLobbyBlurSuppressed(true)
	local playerCount = tonumber(p.playerCount) or #(p.participants or {})
	local text = playerCount <= 1 and "solo" or playerCount == 2 and "twoPlayers" or "threeOrMore"
	preloadCutsceneAssets(text)

	require(ReplicatedStorage.place.Modules.LobbyCutsceneView).WaitLoaded(2.5)
	if not isActive(context) then -- inferred equivalent call
		return
	end

	local result = prepareWorldContext(context)
	if result then
		context.avatarFolder = Instance.new("Folder")
		context.avatarFolder.Name = "CutsceneAvatars_" .. context.launchId
		context.avatarFolder.Parent = context.slot

		local passengerEntries, participant, participant2 = getPassengerEntries(p)
		context.localAvatar = cloneEntryIntoRole(context, passengerEntries, "Player")
		context.secondAvatar = cloneEntryIntoRole(context, participant, "2nd")
		context.thirdAvatar = cloneEntryIntoRole(context, participant2, "3rd")
		hideFirstPersonHead(context.localAvatar)

		local head = context.localAvatar and context.localAvatar:FindFirstChild("Head", true)
		if not head then
			local player = context.slot:FindFirstChild("Player")
			head = player and player:FindFirstChild("Head", true)
		end
		if head and head:IsA("BasePart") then
			setCameraTarget(context, head) -- inferred equivalent call
			startCameraShake(context, LobbyGameStartCutsceneConfig.CameraShake.Interior) -- inferred equivalent call
		end
		fadeFromBlack(LobbyGameStartCutsceneConfig.InitialFadeTime) -- inferred equivalent call

		local tracks = {}
		local v3 = 0
		if playerCount == 2 then
			local track = loadTrack(context, context.localAvatar, v.Person1TwoPlayers)
			local track2 = loadTrack(context, context.secondAvatar, v.Person2)
			if track then
				table.insert(tracks, track)
			end
			if track2 then
				table.insert(tracks, track2)
			end
			v3 = LobbyGameStartCutsceneConfig.PersonStageTimeouts.TwoPlayers
		elseif playerCount >= 3 then
			local track = loadTrack(context, context.localAvatar, v.Person1ThreeOrMore)
			local track2 = loadTrack(context, context.secondAvatar, v.Person2)
			local track3 = loadTrack(context, context.thirdAvatar, v.Person3)
			if track then
				table.insert(tracks, track)
			end
			if track2 then
				table.insert(tracks, track2)
			end
			if track3 then
				table.insert(tracks, track3)
			end
			v3 = LobbyGameStartCutsceneConfig.PersonStageTimeouts.ThreeOrMore
		else
			local seatedIdles = LobbyGameStartCutsceneConfig.Animations.SeatedIdles
			if #seatedIdles > 0 then
				local random = Random.new(hashSeed(context.launchId .. ":soloIdle")) -- inferred equivalent call

				local track = loadTrack(
					context,
					context.localAvatar,
					v.SeatedIdles[random:NextInteger(1, #seatedIdles)]
				)
				if track then
					track.Looped = true
					track:Play(0.2)
				end
			end
		end
		waitForPersonTracks(context, tracks, v3)
	end
	if not isActive(context) then -- inferred equivalent call
		return
	end

	context.prepared = true
	sendReady(context)
	if context.departurePayload then
		beginDeparture(context, context.departurePayload)
	end
end

local function prepareSpectator(context)
	preloadCutsceneAssets("spectator")
	if not isActive(context) then -- inferred equivalent call
		return
	end
	prepareWorldContext(context)
	if not isActive(context) then -- inferred equivalent call
		return
	end
	context.prepared = true
	if context.departurePayload then
		beginDeparture(context, context.departurePayload)
	end
end

local function newContext(p, role)
	local context = {
		launchId = p.launchId,
		slotId = tonumber(p.slotId),
		role = role,
		connections = {},
		tracks = {},
		tweens = {},
		sounds = {},
	}
	contextsByLaunchId[context.launchId] = context
	return context
end

function LobbyGameStartCutscene.Start(p)
	if type(p) ~= "table" or type(p.launchId) ~= "string" then
		return
	end
	if currentContext then
		destroyContext(currentContext, true) -- inferred equivalent call
	end

	local context = newContext(p, "participant")
	currentContext = context
	armDeploy(p)
	enableParticipantLock(context)

	addConnection(context, LocalPlayer.CharacterAdded:Connect(function() -- inferred equivalent call
		if isActive(context) then -- inferred equivalent call
			destroyContext(context, true) -- inferred equivalent call
		end
	end))

	task.delay(LobbyGameStartCutsceneConfig.ParticipantSafetyTimeout, function()
		if isActive(context) and not context.completeSent then -- inferred equivalent call
			warn("[LobbyGameStartCutscene] participant safety timeout restored lobby controls")
			destroyContext(context, true) -- inferred equivalent call
		end
	end)
	task.spawn(function()
		local success, result = xpcall(function()
			prepareParticipant(context, p)
		end, debug.traceback)
		if not success then
			warn("[LobbyGameStartCutscene] participant preparation failed:\n" .. tostring(result))
			if isActive(context) then -- inferred equivalent call
				context.prepared = true
				sendReady(context)
				if context.departurePayload then
					beginDeparture(context, context.departurePayload)
				end
			end
		end
	end)
end

function LobbyGameStartCutscene.PlaySpectator(departurePayload)
	if type(departurePayload) ~= "table" or type(departurePayload.launchId) ~= "string" then
		return nil
	end
	local context = contextsByLaunchId[departurePayload.launchId]
	if context then
		return context
	end

	local context2 = newContext(departurePayload, "spectator")
	task.spawn(function()
		local success, result = xpcall(function()
			prepareSpectator(context2)
		end, debug.traceback)
		if not success then
			warn("[LobbyGameStartCutscene] spectator preparation failed:\n" .. tostring(result))
			if isActive(context2) then -- inferred equivalent call
				context2.prepared = true
				if context2.departurePayload then
					beginDeparture(context2, context2.departurePayload)
				end
			end
		end
	end)
	return context2
end

function LobbyGameStartCutscene.StartDeparture(departurePayload)
	if type(departurePayload) ~= "table" or type(departurePayload.launchId) ~= "string" then
		return
	end
	local context = contextsByLaunchId[departurePayload.launchId]
		or LobbyGameStartCutscene.PlaySpectator(departurePayload)

	if not context then
		return
	end
	context.departurePayload = departurePayload
	if context.prepared then
		beginDeparture(context, departurePayload)
	end
end

function LobbyGameStartCutscene.OnTeleportFailed(): boolean
	local teleportPresenter = getTeleportPresenter()
	if teleportPresenter then teleportPresenter.Dismiss("TeleportFailed") end
	if currentContext then
		destroyContext(currentContext, true) -- inferred equivalent call
		return true
	end
	return false
end

function LobbyGameStartCutscene.Abort()
	local teleportPresenter = getTeleportPresenter()
	if teleportPresenter then teleportPresenter.Dismiss("CutsceneAbort") end
	if currentContext then
		destroyContext(currentContext, true) -- inferred equivalent call
	end
end

return LobbyGameStartCutscene