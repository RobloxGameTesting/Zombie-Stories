local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local CameraController = require(ReplicatedStorage.common.ZS_Framework.Modules.Controllers.CameraController)
local LoadoutRigSpin = require(script.Parent:WaitForChild("LoadoutRigSpin"))
local LobbyWorldCharacterHider = require(script.Parent.LobbyWorldCharacterHider)
local LobbyNet = require(script.Parent.LobbyNet)

local LocalPlayer = Players.LocalPlayer
local clone
local loadoutRoomHolder
local loadoutTransition
local band
local numberValue
local tween
local debounce = false
local isPlaying = false
local flag = false
local count = 0
local v

local enabled
local fieldOfView
local volume
local sound
local sound2
local ost
local tweens = {}
local cameraHandler
local isPhysicalLobbyMode = true
local destroyingConnection
local lastSceneActive = false
local list = {}

local LoadoutTransition = {}

local function findDescendantBounded(instance, name, value: number?)
	if not instance then
		return nil
	end

	value = value or 32
	local list = { { Instance = instance, Depth = 0 } }
	local i = 1

	while list[i] do
		local item = list[i]
		i += 1

		for _, instance2 in ipairs(item.Instance:GetChildren()) do
			if instance2.Name == name then
				return instance2
			end
			if value > item.Depth then
				table.insert(list, { Instance = instance2, Depth = item.Depth + 1 })
			end
		end
	end

	return nil
end

local function getOrCreateSound(name, soundId, volume) -- 2 equivalent calls inferred from this helper
	local sound = SoundService:FindFirstChild(name)
	if not sound or not sound:IsA("Sound") then
		sound = Instance.new("Sound")
		sound.Name = name
		sound.Parent = SoundService
	end
	sound.SoundId = soundId
	sound.Volume = volume
	return sound
end

local function setupAudio()
	if sound2 and sound then
		return
	end

	sound2 = getOrCreateSound("LoadoutWhoosh", "rbxassetid://107076888894601", 0.65) -- inferred equivalent call
	local interface = SoundService:FindFirstChild("Primary")
		and (SoundService.Primary:FindFirstChild("Interface") or SoundService.Primary:FindFirstChild("SFX"))
	if interface and interface:IsA("SoundGroup") then
		sound2.SoundGroup = interface
	end

	sound = getOrCreateSound("LoadoutAmbience", "rbxassetid://72114008377708", 0) -- inferred equivalent call
	sound.Looped = true
	local music = SoundService:FindFirstChild("Primary") and SoundService.Primary:FindFirstChild("Music")
	if music and music:IsA("SoundGroup") then
		sound.SoundGroup = music
	end

	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ sound2, sound })
		end)
	end)
end

local function setupGui()
	if loadoutTransition then
		return
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	loadoutTransition = playerGui:FindFirstChild("LoadoutTransition")
	if not loadoutTransition or not loadoutTransition:IsA("ScreenGui") then
		loadoutTransition = Instance.new("ScreenGui")
		loadoutTransition.Name = "LoadoutTransition"
		loadoutTransition.ResetOnSpawn = false
		loadoutTransition.DisplayOrder = 900
		loadoutTransition.ZIndexBehavior = Enum.ZIndexBehavior.Global
		loadoutTransition.Parent = playerGui
	end
	loadoutTransition.IgnoreGuiInset = true
	loadoutTransition.ScreenInsets = Enum.ScreenInsets.None
	loadoutTransition.ClipToDeviceSafeArea = false

	band = loadoutTransition:FindFirstChild("Band")
	if not band or not band:IsA("Frame") then
		band = Instance.new("Frame")
		band.Name = "Band"
		band.BackgroundColor3 = Color3.new(0, 0, 0)
		band.BorderSizePixel = 0
		band.Size = UDim2.fromScale(1, 3)
		band.AnchorPoint = Vector2.new(0.5, 0.5)
		band.Position = UDim2.fromScale(0.5, -1.5)
		band.Parent = loadoutTransition
	end

	local uiGradient = band:FindFirstChildOfClass("UIGradient")
	if not uiGradient then
		uiGradient = Instance.new("UIGradient")
		uiGradient.Parent = band
	end
	uiGradient.Rotation = 90
	uiGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.22, 0),
		NumberSequenceKeypoint.new(0.78, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	loadoutTransition.Enabled = false
end

local function sanitizeRoom(instance)
	local descendantBounded = findDescendantBounded(instance, "LoadoutChar")
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("BasePart") then
			local isDescendant = descendantBounded and descendant:IsDescendantOf(descendantBounded)
			descendant.Anchored = not isDescendant
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			if isDescendant then
				descendant.Massless = true
				descendant.AssemblyLinearVelocity = Vector3.zero
				descendant.AssemblyAngularVelocity = Vector3.zero
			end
		elseif descendant:IsA("Humanoid") then
			descendant.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end

	local descendantBounded2 = descendantBounded and findDescendantBounded(descendantBounded, "HumanoidRootPart")
	if descendantBounded2 and descendantBounded2:IsA("BasePart") then
		descendantBounded2.Anchored = true
		if not descendantBounded.PrimaryPart then
			descendantBounded.PrimaryPart = descendantBounded2
		end
	end
end

local function ensureLoadoutRoom()
	if clone then
		return clone
	end

	local place = ReplicatedStorage:WaitForChild("place", 30)
	local loadoutRoom = place and place:WaitForChild("LoadoutRoom", 30)
	assert(loadoutRoom, "ReplicatedStorage.place.LoadoutRoom is required by the lobby loadout")

	loadoutRoomHolder = Instance.new("Folder")
	loadoutRoomHolder.Name = "LoadoutRoomHolder"
	loadoutRoomHolder.Parent = script
	clone = loadoutRoom:Clone()
	clone.Parent = loadoutRoomHolder
	sanitizeRoom(clone)
	return clone
end

local function setBandPosition(yScale) -- 6 equivalent calls inferred from this helper
	if band then
		band.Position = UDim2.fromScale(0.5, yScale)
	end
end

local function setMusicTween(instance, goal) -- 4 equivalent calls inferred from this helper
	if not instance then
		return
	end
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(0.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		goal
	)
	table.insert(tweens, tween)
	tween:Play()
end

local function cancelMusicTweens() -- 2 equivalent calls inferred from this helper
	for _, tween in ipairs(tweens) do
		tween:Cancel()
	end
	table.clear(tweens)
end

local function crossfadeIn()
	if not sound then
		return
	end
	volume = ost and ost.Volume or nil
	if ost then
		setMusicTween(ost, { Volume = 0 }) -- inferred equivalent call
	end
	sound.Volume = 0
	if not sound.Playing then
		sound:Play()
	end
	setMusicTween(sound, { Volume = 0.35 }) -- inferred equivalent call
end

local function crossfadeOut()
	if not sound then
		return
	end
	if ost and volume ~= nil then
		setMusicTween(ost, { Volume = volume }) -- inferred equivalent call
	end
	setMusicTween(sound, { Volume = 0 }) -- inferred equivalent call
	local thisCount = count
	task.delay(0.6, function()
		if thisCount == count and sound and sound.Parent then
			sound:Stop()
		end
	end)
end

local function setSceneActive(sceneActive)
	if lastSceneActive == sceneActive then
		return
	end
	lastSceneActive = sceneActive
	for _, callback in ipairs(list) do
		task.spawn(callback, sceneActive)
	end
end

local function mount() -- 3 equivalent calls inferred from this helper
	local loadoutRoom = ensureLoadoutRoom()
	loadoutRoom.Parent = workspace:FindFirstChild("Ignore") or workspace
	setSceneActive(true)
	return loadoutRoom
end

local function unmount() -- 3 equivalent calls inferred from this helper
	if clone and loadoutRoomHolder then
		clone.Parent = loadoutRoomHolder
	end
	setSceneActive(false)
end

local function bindRenderStep(dt) -- 2 equivalent calls inferred from this helper
	if debounce then
		return
	end
	debounce = true
	RunService:BindToRenderStep("LoadoutCameraTransition", Enum.RenderPriority.Camera.Value + 2, function()
		if dt ~= count or not v then
			return
		end

		local value = numberValue and numberValue.Value or 0
		setBandPosition(v.BandStart + (v.BandEnd - v.BandStart) * value) -- inferred equivalent call
		if not v.DriveCamera then
			return
		end

		local currentCamera = workspace.CurrentCamera
		if not currentCamera then
			return
		end
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CameraSubject = nil
		local cframe = if v.LiveCamera then currentCamera.CFrame else v.BaseCFrame
		currentCamera.CFrame = CFrame.new(0, v.OffsetStart + (v.OffsetEnd - v.OffsetStart) * value, 0) * cframe
	end)
end

local function unbindRenderStep() -- 4 equivalent calls inferred from this helper
	if debounce then
		RunService:UnbindFromRenderStep("LoadoutCameraTransition")
		debounce = false
	end
end

local function runPhase(
	p,
	duration,
	easingDirection,
	baseCFrame,
	offsetStart,
	offsetEnd,
	bandStart,
	bandEnd,
	driveCamera,
	p2
)
	if p ~= count or not isPlaying then
		return false
	end
	if not numberValue then
		numberValue = Instance.new("NumberValue")
	end
	numberValue.Value = 0
	v = {
		BaseCFrame = baseCFrame,
		OffsetStart = offsetStart,
		OffsetEnd = offsetEnd,
		BandStart = bandStart,
		BandEnd = bandEnd,
		DriveCamera = driveCamera,
		LiveCamera = p2 == true,
	}

	tween = TweenService:Create(numberValue, TweenInfo.new(duration, Enum.EasingStyle.Quint, easingDirection), {
		Value = 1,
	})
	local thisTween = tween
	thisTween:Play()
	thisTween.Completed:Wait()
	local v2 = p == count and isPlaying
	if tween == thisTween then
		tween = nil
	end
	return v2
end

local function finishTransition() -- 3 equivalent calls inferred from this helper
	if numberValue then
		numberValue:Destroy()
		numberValue = nil
	end
	v = nil
	isPlaying = false
	tween = nil
	if loadoutTransition then
		loadoutTransition.Enabled = false
	end
	setBandPosition(-1.5) -- inferred equivalent call
end

local function playWhoosh() -- 2 equivalent calls inferred from this helper
	if sound2 then
		sound2:Play()
	end
end

function LoadoutTransition.Init(options)
	options = options or {}
	if options.NametagController then
		LobbyWorldCharacterHider.SetNametagController(options.NametagController)
	end
	if options.OST then
		ost = options.OST
	end
	if options.cameraHandler then
		cameraHandler = options.cameraHandler
	end
	if options.IsPhysicalLobbyMode ~= nil then
		isPhysicalLobbyMode = options.IsPhysicalLobbyMode
	end
	setupGui()
	setupAudio()
	ensureLoadoutRoom()
	if options.MenuGui and not destroyingConnection then
		destroyingConnection = options.MenuGui.Destroying:Connect(function()
			LoadoutTransition.ForceRestore()
		end)
	end
end

function LoadoutTransition.GetLoadoutRoom()
	return ensureLoadoutRoom()
end

function LoadoutTransition.FindDescendant(p, name)
	return findDescendantBounded(p or ensureLoadoutRoom(), name)
end

function LoadoutTransition.GetLoadoutCameraPart()
	return findDescendantBounded(ensureLoadoutRoom(), "LoadoutCameraPart")
end

function LoadoutTransition.GetLoadoutCharacter()
	return findDescendantBounded(ensureLoadoutRoom(), "LoadoutChar")
end

function LoadoutTransition.Mount()
	return mount() -- inferred equivalent call
end

function LoadoutTransition.Unmount()
	unmount() -- inferred equivalent call
end

function LoadoutTransition.IsPlaying()
	return isPlaying
end

function LoadoutTransition.OnSceneChanged(callback)
	table.insert(list, callback)
	task.spawn(callback, lastSceneActive)
end

function LoadoutTransition.RefreshRigSpin()
	LoadoutRigSpin.Refresh()
end

function LoadoutTransition.PlayEnter(callback): boolean
	if isPlaying then
		LoadoutTransition.ForceRestore(true)
	end
	if flag then
		if callback then
			callback()
		end
		return true
	end

	LobbyNet.setLoadoutEditing(true)
	LoadoutTransition.Init()
	isPlaying = true
	flag = false
	count += 1
	local v = count
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		LobbyNet.setLoadoutEditing(false)
		finishTransition() -- inferred equivalent call
		return false
	end
	enabled = nil
	if CameraController.Enabled then
		enabled = true
		CameraController:SetEnabled(false)
	end
	fieldOfView = currentCamera.FieldOfView
	playWhoosh() -- inferred equivalent call
	crossfadeIn()
	loadoutTransition.Enabled = true
	setBandPosition(-1.5) -- inferred equivalent call
	bindRenderStep(v) -- inferred equivalent call

	local cframe = currentCamera.CFrame
	if not runPhase(v, 0.55, Enum.EasingDirection.In, cframe, 0, 28, -1.5, 0.5, true) then
		return false
	end
	local loadoutRoom = mount() -- inferred equivalent call
	LobbyWorldCharacterHider.SetHidden("LoadoutTransition", true)
	local descendantBounded = findDescendantBounded(loadoutRoom, "LoadoutCameraPart")
	if not descendantBounded or not descendantBounded:IsA("BasePart") then
		LoadoutTransition.ForceRestore()
		return false
	end
	local descendantBoundedCFrame = descendantBounded.CFrame
	currentCamera.CFrame = CFrame.new(0, -10, 0) * descendantBoundedCFrame
	currentCamera.FieldOfView = 60
	if callback then
		callback()
	end

	if not runPhase(
		v,
		0.7,
		Enum.EasingDirection.Out,
		descendantBoundedCFrame,
		-10,
		0,
		0.5,
		2.5,
		true
	) then
		return false
	end

	currentCamera.CFrame = descendantBoundedCFrame
	unbindRenderStep() -- inferred equivalent call
	finishTransition() -- inferred equivalent call
	flag = true
	LoadoutRigSpin.Enable(LoadoutTransition.GetLoadoutCharacter(), { Reset = true })
	return true
end

function LoadoutTransition.PlayExit(callback): boolean
	if isPlaying or not flag then
		LobbyNet.setLoadoutEditing(false)
		if isPlaying then
			LoadoutTransition.ForceRestore()
		end
		if callback then
			callback()
		end
		return false
	end

	LoadoutTransition.Init()
	isPlaying = true
	count += 1
	local v = count
	local currentCamera = workspace.CurrentCamera
	local loadoutCameraPart = LoadoutTransition.GetLoadoutCameraPart()
	if not currentCamera or not loadoutCameraPart or not loadoutCameraPart:IsA("BasePart") then
		LoadoutTransition.ForceRestore()
		return false
	end
	playWhoosh() -- inferred equivalent call

	crossfadeOut()
	loadoutTransition.Enabled = true
	setBandPosition(2.5) -- inferred equivalent call
	bindRenderStep(v) -- inferred equivalent call
	local cframe = loadoutCameraPart.CFrame

	if not runPhase(v, 0.55, Enum.EasingDirection.In, cframe, 0, -10, 2.5, 0.5, true) then
		return false
	end

	LobbyNet.setLoadoutEditing(false)
	if callback then
		callback()
	end
	LoadoutRigSpin.Disable()
	LoadoutRigSpin.Reset()
	unmount() -- inferred equivalent call
	LobbyWorldCharacterHider.SetHidden("LoadoutTransition", false)
	if fieldOfView then
		currentCamera.FieldOfView = fieldOfView
	end

	if isPhysicalLobbyMode then
		if enabled ~= nil then
			CameraController:SetEnabled(enabled == true)
		end
	else
		if cameraHandler then
			cameraHandler.CycleCamera = true
			cameraHandler.CameraTween:Play()
		end
		currentCamera.FieldOfView = 50
	end

	if not runPhase(
		v,
		0.7,
		Enum.EasingDirection.Out,
		cframe,
		-10,
		0,
		0.5,
		-1.5,
		false,
		false
	) then
		return false
	end
	unbindRenderStep() -- inferred equivalent call
	cancelMusicTweens() -- inferred equivalent call
	finishTransition() -- inferred equivalent call

	flag = false
	enabled = nil
	fieldOfView = nil
	volume = nil
	return true
end

function LoadoutTransition.HoldForPanel()
	LoadoutRigSpin.Disable()
	count += 1
	if tween then
		tween:Cancel()
		tween = nil
	end
	unbindRenderStep() -- inferred equivalent call
	if numberValue then
		numberValue:Destroy()
		numberValue = nil
	end
	v = nil
	if loadoutTransition then
		loadoutTransition.Enabled = false
	end
	setBandPosition(-1.5) -- inferred equivalent call
	isPlaying = false
end

LoadoutTransition.HoldForModding = LoadoutTransition.HoldForPanel

function LoadoutTransition.ResumeLoadoutCamera(): boolean
	LoadoutTransition.Init()
	local currentCamera = workspace.CurrentCamera
	local loadoutCameraPart = LoadoutTransition.GetLoadoutCameraPart()
	if not currentCamera or not loadoutCameraPart or not loadoutCameraPart:IsA("BasePart") then
		return false
	end

	LobbyNet.setLoadoutEditing(true)
	mount() -- inferred equivalent call
	LobbyWorldCharacterHider.SetHidden("LoadoutTransition", true)
	CameraController:SetEnabled(false)
	currentCamera.CameraType = Enum.CameraType.Scriptable
	currentCamera.CameraSubject = nil
	currentCamera.CFrame = loadoutCameraPart.CFrame

	TweenService:Create(
		currentCamera,
		TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ FieldOfView = 60 }
	):Play()
	flag = true
	LoadoutRigSpin.Enable(LoadoutTransition.GetLoadoutCharacter())
	return true
end

function LoadoutTransition.ResumeFromModding()
	return LoadoutTransition.ResumeLoadoutCamera()
end

function LoadoutTransition.ForceRestore(flag2)
	if not flag2 then
		LobbyNet.setLoadoutEditing(false)
	end
	count += 1
	if tween then
		tween:Cancel()
		tween = nil
	end
	unbindRenderStep() -- inferred equivalent call
	cancelMusicTweens() -- inferred equivalent call

	if numberValue then
		numberValue:Destroy()
		numberValue = nil
	end
	v = nil
	if loadoutTransition then
		loadoutTransition.Enabled = false
	end
	setBandPosition(-1.5) -- inferred equivalent call
	LoadoutRigSpin.Disable()
	LoadoutRigSpin.Reset()
	unmount() -- inferred equivalent call
	LobbyWorldCharacterHider.SetHidden("LoadoutTransition", false)

	local currentCamera = workspace.CurrentCamera
	if currentCamera and fieldOfView then
		currentCamera.FieldOfView = fieldOfView
	end
	if enabled ~= nil then
		CameraController:SetEnabled(enabled)
	end
	if not isPhysicalLobbyMode and cameraHandler then
		cameraHandler.CycleCamera = true
		cameraHandler.CameraTween:Play()
	end
	if sound then
		sound:Stop()
		sound.Volume = 0
	end
	if ost and volume ~= nil then
		ost.Volume = volume
	end
	isPlaying = false
	flag = false
	enabled = nil
	fieldOfView = nil
	volume = nil
end

return LoadoutTransition