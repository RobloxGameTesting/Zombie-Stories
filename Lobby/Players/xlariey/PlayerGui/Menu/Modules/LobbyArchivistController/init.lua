local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Documents = require(ReplicatedStorage.common.Documents)
local Settings = require(ReplicatedStorage.common.Settings)
local LobbyDocumentIndexUI = require(script.Parent.LobbyDocumentIndexUI)
local LobbyDialogueController = require(script.Parent.LobbyDialogueController)
local LobbyWorldCharacterHider = require(script.Parent.LobbyWorldCharacterHider)

local controllers = ReplicatedStorage.common.ZS_Framework.Modules.Controllers
local CameraController = require(controllers.CameraController)
local CutsceneController = require(controllers.CutsceneController)
local HUDController = require(controllers.HUDController)
local LocalPlayerController = require(controllers.LocalPlayerController)
local WeaponController = require(controllers.WeaponController)

local LocalPlayer = Players.LocalPlayer
local LobbyArchivistController = {}

local v = {
	ChairSlide = {
		name = "ArchivistChairSlideSfx",
		soundId = "rbxassetid://9113775393",
		volume = 0.7,
		minDistance = 5,
		maxDistance = 45,
	},
	DeviceOn = {
		name = "ArchivistDeviceTurnOnSfx",
		soundId = "rbxassetid://4448964821",
		volume = 0.6,
		minDistance = 3,
		maxDistance = 30,
	},
	DeviceOff = {
		name = "ArchivistDeviceTurnOffSfx",
		soundId = "rbxassetid://107831568997419",
		volume = 0.6,
		minDistance = 3,
		maxDistance = 30,
	},
}

local currentState
local serial = 0
local destroyingConnection
local sounds = {}
local done = false

for k, v2 in pairs(v) do
	local sound = Instance.new("Sound")
	sound.Name = v2.name .. "Preload"
	sound.SoundId = v2.soundId
	sound.Volume = v2.volume
	sound.Parent = script
	sounds[k] = sound
end

local function disconnect(connection) -- 5 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local fn

local function cloneTable(p) -- 14 equivalent calls inferred from this helper
	return if type(p) == "table" then table.clone(p) else {}
end

local function findDeviceScreen(npc): Instance? -- 2 equivalent calls inferred from this helper
	local personalDevice = npc:FindFirstChild("personalDevice", true)
	local screen = personalDevice and personalDevice:FindFirstChild("screen", true)
	return if screen and screen:IsA("BasePart") then screen else nil
end

local function findBasePart(part) -- 3 equivalent calls inferred from this helper
	if not part then
		return nil
	elseif part:IsA("BasePart") then
		return part
	end
	return part:FindFirstChildWhichIsA("BasePart", true)
end

local function preloadSounds()
	if done then
		return
	end
	done = true

	local sounds2 = {}
	for _, sound in pairs(sounds) do
		table.insert(sounds2, sound)
	end
	local success, result = pcall(function()
		ContentProvider:PreloadAsync(sounds2)
	end)
	if not success then
		warn("[LobbyArchivistController] Could not preload Archivist sounds:", result)
	end
end

local function createInteractionSounds(state)
	local basePart = findBasePart(state.npc:FindFirstChild("chair", true)) -- inferred equivalent call
		or findBasePart(state.npc:FindFirstChild("HumanoidRootPart")) -- inferred equivalent call
		or findBasePart(state.npc) -- inferred equivalent call
	local deviceScreen = findDeviceScreen(state.npc) or basePart -- inferred equivalent call
	local primary = SoundService:FindFirstChild("Primary")

	state.sounds = {}
	for k, v2 in pairs(v) do
		local clone = sounds[k]:Clone()
		clone.Name = v2.name
		clone.Looped = false
		clone.RollOffMode = Enum.RollOffMode.InverseTapered
		clone.RollOffMinDistance = v2.minDistance
		clone.RollOffMaxDistance = v2.maxDistance
		if primary and primary:IsA("SoundGroup") then
			clone.SoundGroup = primary
		end
		clone.Parent = if k == "ChairSlide" then basePart or SoundService else deviceScreen or SoundService
		state.sounds[k] = clone
	end
end

local function playSoundCue(state, key) -- 5 equivalent calls inferred from this helper
	local sound = state.sounds and state.sounds[key]
	if not sound or not sound.Parent then
		return
	end
	if sound.IsPlaying then
		sound:Stop()
	end
	sound.TimePosition = 0
	sound:Play()
end

local function cancelPendingSoundCue(state) -- 2 equivalent calls inferred from this helper
	state.pendingSoundCueToken = nil
end

local function playDelayedSoundCue(state, p, duration) -- 1 equivalent call inferred from this helper
	local pendingSoundCueToken = {}
	state.pendingSoundCueToken = pendingSoundCueToken
	task.delay(duration, function()
		if state.pendingSoundCueToken ~= pendingSoundCueToken then
			return
		end
		state.pendingSoundCueToken = nil
		if currentState ~= state or state.aborting or state.finishing then
			return
		end
		playSoundCue(state, p) -- inferred equivalent call
	end)
end

local function destroyInteractionSounds(state)
	cancelPendingSoundCue(state) -- inferred equivalent call
	for _, sound in pairs(state.sounds or {}) do
		sound:Stop()
		sound:Destroy()
	end
	state.sounds = nil
end

local function findAuthoredSurface(assets) -- 1 equivalent call inferred from this helper
	return assets and assets:FindFirstChildWhichIsA("SurfaceGui", true) or nil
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

local function stopAnimation(state) -- 4 equivalent calls inferred from this helper
	local animationCleanup = state.animationCleanup
	state.animationCleanup = nil
	if animationCleanup then
		pcall(animationCleanup)
	end
end

local function stopLookAt(state) -- 3 equivalent calls inferred from this helper
	local lookAtCleanup = state.lookAtCleanup
	state.lookAtCleanup = nil
	if lookAtCleanup then
		pcall(lookAtCleanup)
	end
end

local function replaceAnimation(state, p)
	if not state.director or not state.npc.Parent then
		stopAnimation(state) -- inferred equivalent call
		return nil, nil, nil
	end

	local animationCleanup = state.animationCleanup

	local animationCleanup2, v, v2 = state.director:PlaySequence(state.npc, p, Enum.AnimationPriority.Action)
	state.animationCleanup = animationCleanup2
	if animationCleanup and animationCleanup ~= animationCleanup2 then
		pcall(animationCleanup)
	end
	return animationCleanup2, v, v2
end

local function waitForSignal(object, duration)
	local bindableEvent = Instance.new("BindableEvent")
	local done = false
	local v = "timeout"

	local function settle(value: string?) -- 1 equivalent call inferred from this helper
		if done then
			return
		end
		done = true
		v = value or "completed"
		bindableEvent:Fire()
	end

	local connection = object:Connect(settle)
	task.delay(duration, function()
		settle("timeout") -- inferred equivalent call
	end)
	bindableEvent.Event:Wait()
	disconnect(connection) -- inferred equivalent call
	bindableEvent:Destroy()
	return v
end

local function playAndWait(state, p, value: number?, p2) -- 1 equivalent call inferred from this helper
	local animationCleanup, object = replaceAnimation(state, p)
	if not animationCleanup or not object then
		return "invalid"
	end
	if p2 then
		playSoundCue(state, p2) -- inferred equivalent call
	end

	local result = waitForSignal(object, value or 7)
	if state.animationCleanup == animationCleanup then
		stopAnimation(state) -- inferred equivalent call
	end
	return result
end

local function playAttentionIdle(state) -- 1 equivalent call inferred from this helper
	replaceAnimation(state, {
		{ id = "rbxassetid://76846303570457", looped = true },
	})
end

local function playAttentionTransition(state, id, value: number?, p, duration)
	local animationCleanup, v, v2 = replaceAnimation(state, {
		{ id = id or "rbxassetid://111202043693235", looped = false },
		{ id = "rbxassetid://76846303570457", looped = true },
	})
	if not animationCleanup or not v or not v2 then
		return "invalid"
	end
	if p then
		if duration and duration > 0 then
			playDelayedSoundCue(state, p, duration) -- inferred equivalent call
		else
			playSoundCue(state, p) -- inferred equivalent call
		end
	end

	local bindableEvent = Instance.new("BindableEvent")
	state.transitionGate = bindableEvent
	local connection = v2:Connect(function(_, kind)
		if kind == "rbxassetid://76846303570457" then
			bindableEvent:Fire("completed")
		end
	end)
	local connection2 = v:Connect(function(p)
		bindableEvent:Fire(p)
	end)
	local result = waitForSignal(bindableEvent.Event, value or 15)
	disconnect(connection) -- inferred equivalent call
	disconnect(connection2) -- inferred equivalent call
	if state.transitionGate == bindableEvent then
		state.transitionGate = nil
	end
	bindableEvent:Destroy()

	if result == "timeout" and currentState == state and not state.aborting then
		playAttentionIdle(state) -- inferred equivalent call
	end
	return result
end

local function cameraTarget(data): CFrame?
	local screen = data.screen
	if not screen or not screen.Parent then
		return nil
	end

	if data.zoomPoint then
		local worldPoint = screen.CFrame:PointToWorldSpace(data.zoomPoint)
		local unit = screen.CFrame:VectorToWorldSpace(data.zoomNormal).Unit
		return CFrame.lookAt(worldPoint + unit * 0.55, worldPoint, screen.CFrame.UpVector)
	end

	local position = screen.Position
	return CFrame.lookAt(position + screen.CFrame.LookVector * 2.2, position, screen.CFrame.UpVector)
end

local function restoreHiddenSurfaceGuis(options)
	for k, enabled in pairs(options.hiddenSurfaceGuis or {}) do
		if k.Parent then
			k.Enabled = enabled
		end
	end
	table.clear(options.hiddenSurfaceGuis or {})
end

local function hideScreenGuis(state)
	state.screenGuiState = {}
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end
	for _, screenGui in ipairs(playerGui:GetChildren()) do
		if screenGui:IsA("ScreenGui") and screenGui.Name ~= "SettingsGui" then
			state.screenGuiState[screenGui] = screenGui.Enabled
			screenGui.Enabled = false
		end
	end
end

local function restoreScreenGuis(state)
	for k, enabled in pairs(state.screenGuiState or {}) do
		if k.Parent then
			k.Enabled = enabled
		end
	end
	state.screenGuiState = nil
end

local function destroyDocumentSurface(state)
	fn(state)
	for _, documentConnection in ipairs(state.documentConnections or {}) do
		disconnect(documentConnection) -- inferred equivalent call
	end

	table.clear(state.documentConnections or {})

	if state.scope then
		state.scope:doCleanup()
		state.scope = nil
	end
	if state.surfaceGui then
		state.surfaceGui:Destroy()
		state.surfaceGui = nil
	end
	if state.screen and state.screen.Parent and state.screenCanQuery ~= nil then
		state.screen.CanQuery = state.screenCanQuery
	end
	restoreHiddenSurfaceGuis(state)
end

local function snapshotCameraAndControls(state): boolean
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then
		return false
	end
	state.camera = currentCamera
	state.cameraState = {
		cameraType = currentCamera.CameraType,
		cameraSubject = currentCamera.CameraSubject,
		cframe = currentCamera.CFrame,
		fieldOfView = currentCamera.FieldOfView,
	}
	state.controllerState = {
		cameraEnabled = CameraController.Enabled,
		hudVisible = HUDController.IsVisible,
		movementEnabled = LocalPlayerController.MovementEnabled,
	}
	return true
end

local function destroyCameraTransition(state) -- 1 equivalent call inferred from this helper
	if state.cameraTransitionTween then
		state.cameraTransitionTween:Cancel()
		state.cameraTransitionTween:Destroy()
		state.cameraTransitionTween = nil
	end
	if state.cameraTransitionProgress then
		state.cameraTransitionProgress:Destroy()
		state.cameraTransitionProgress = nil
	end
	state.cameraTransitionStartCFrame = nil
	state.cameraTransitionStartFov = nil
end

local function startDeviceCamera(state): boolean
	if not snapshotCameraAndControls(state) then
		return false
	end

	pcall(function()
		CutsceneController:SetCutsceneEnabled(true)
	end)
	state.cutsceneEnabled = true
	Settings.SetSuppressed("LobbyArchivist", true)
	hideScreenGuis(state)
	LobbyWorldCharacterHider.SetHidden(state, true)
	state.worldCharactersHidden = true

	local camera = state.camera
	local cameraState = state.cameraState

	camera.CameraType = Enum.CameraType.Scriptable
	camera.CameraSubject = nil
	camera.CFrame = cameraState.cframe
	camera.FieldOfView = cameraState.fieldOfView
	state.cameraTransitionStartCFrame = cameraState.cframe
	state.cameraTransitionStartFov = cameraState.fieldOfView

	local archivistCameraTransition = Instance.new("NumberValue")
	archivistCameraTransition.Name = "ArchivistCameraTransition"
	state.cameraTransitionProgress = archivistCameraTransition
	local tween = TweenService:Create(
		archivistCameraTransition,
		TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ Value = 1 }
	)
	state.cameraTransitionTween = tween

	state.renderStepName = "LobbyArchivistDocuments_" .. state.serial
	RunService:BindToRenderStep(state.renderStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if currentState ~= state or state.restoring then
			return
		end
		local currentCamera = Workspace.CurrentCamera
		local cameraTarget2 = cameraTarget(state)
		if not currentCamera or not cameraTarget2 then
			return
		end
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CameraSubject = nil

		local cameraTransitionProgress = state.cameraTransitionProgress
		local value = if cameraTransitionProgress then cameraTransitionProgress.Value else 1
		if value < 1 and state.cameraTransitionStartCFrame then
			currentCamera.CFrame = state.cameraTransitionStartCFrame:Lerp(cameraTarget2, value)
			currentCamera.FieldOfView = state.cameraTransitionStartFov + (45 - state.cameraTransitionStartFov) * value
		else
			local alpha = 1 - math.exp(-11 * dt)
			currentCamera.CFrame = currentCamera.CFrame:Lerp(cameraTarget2, alpha)
			currentCamera.FieldOfView += (45 - currentCamera.FieldOfView) * math.min(1, dt * 11)
		end
	end)
	tween:Play()
	return true
end

local function restoreCameraAndControls(state, flag)
	if state.controlsRestored then
		return
	end
	if
		not (
			state.cameraState
			or state.controllerState
			or state.screenGuiState
			or state.cutsceneEnabled
			or state.renderStepName
		)
	then
		state.controlsRestored = true
		return
	elseif state.restoreInProgress then
		if not flag and state.cameraReturnTween then
			state.cameraReturnTween:Cancel()
		end
		repeat
			task.wait()
		until state.controlsRestored or not state.restoreInProgress
		return
	end
	state.restoreInProgress = true

	if state.renderStepName then
		RunService:UnbindFromRenderStep(state.renderStepName)
		state.renderStepName = nil
	end
	destroyCameraTransition(state) -- inferred equivalent call

	local currentCamera = Workspace.CurrentCamera
	local cameraState = state.cameraState
	if flag and currentCamera and cameraState then
		currentCamera.CameraType = Enum.CameraType.Scriptable
		local tween = TweenService:Create(
			currentCamera,
			TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ CFrame = cameraState.cframe, FieldOfView = cameraState.fieldOfView }
		)
		state.cameraReturnTween = tween
		tween:Play()
		tween.Completed:Wait()
		state.cameraReturnTween = nil
		tween:Destroy()
	end

	if state.cutsceneEnabled then
		pcall(function()
			CutsceneController:SetCutsceneEnabled(false)
		end)
		state.cutsceneEnabled = false
	end

	local controllerState = state.controllerState
	if controllerState then
		pcall(function()
			CameraController:SetEnabled(controllerState.cameraEnabled)
		end)
		pcall(function()
			HUDController:SetVisible(controllerState.hudVisible)
		end)
		pcall(function()
			LocalPlayerController:SetMovementEnabled(controllerState.movementEnabled)
		end)
	end
	restoreScreenGuis(state)
	Settings.SetSuppressed("LobbyArchivist", false)

	if state.worldCharactersHidden then
		LobbyWorldCharacterHider.SetHidden(state, false)
		state.worldCharactersHidden = nil
	end

	pcall(function()
		WeaponController:ForceUnequip()
	end)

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
	state.cameraState = nil
	state.controllerState = nil
	state.controlsRestored = true
	state.restoreInProgress = false
end

local function updateDocumentValues(data, p)
	if type(p) ~= "table" or not data.unlocked or not data.viewed then
		return
	elseif type(p.unlocked) == "table" then
		local tbl = cloneTable(p.unlocked) -- inferred equivalent call
		data.unlocked:set(tbl)
		if type(data.deps.Data) == "table" then
			if type(data.deps.Data.Documents) ~= "table" then
				data.deps.Data.Documents = {}
			end
			data.deps.Data.Documents.Unlocked = cloneTable(tbl) -- inferred equivalent call
		end
	end
	if type(p.viewed) == "table" then
		local tbl = cloneTable(p.viewed) -- inferred equivalent call
		data.viewed:set(tbl)
		if type(data.deps.Data) == "table" then
			if type(data.deps.Data.Documents) ~= "table" then
				data.deps.Data.Documents = {}
			end
			data.deps.Data.Documents.Viewed = cloneTable(tbl) -- inferred equivalent call
		end
	end
	Documents.ClientState = {
		unlocked = cloneTable(Fusion.peek(data.unlocked)), -- inferred equivalent call
		viewed = cloneTable(Fusion.peek(data.viewed)), -- inferred equivalent call
	}
end

local function raycastDocumentScreen(state, vector): RaycastResult?
	if not state.screen or not state.screen.Parent then
		return nil
	end
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then
		return nil
	end
	local ray = currentCamera:ViewportPointToRay(vector.X, vector.Y)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { state.screen }
	return Workspace:Raycast(ray.Origin, ray.Direction * 20, raycastParams)
end

local function documentViewportHit(state, vector, documentHeaderHeight)
	local result = raycastDocumentScreen(state, vector)
	if not result or result.Instance ~= state.screen then
		return nil
	end

	local surfaceGui = state.surfaceGui
	if not surfaceGui or surfaceGui.CanvasSize.Magnitude <= 0 then
		return nil
	end
	local localPoint = state.screen.CFrame:PointToObjectSpace(result.Position)
	local product = (0.5 - localPoint.Y / state.screen.Size.Y) * surfaceGui.CanvasSize.Y
	if documentHeaderHeight and product < documentHeaderHeight then
		return nil
	end
	return localPoint, state.screen.CFrame:VectorToObjectSpace(result.Normal)
end

local function documentViewportPosition(input) -- 1 equivalent call inferred from this helper
	if input.UserInputType == Enum.UserInputType.Touch then
		local guiInset = GuiService:GetGuiInset()
		return Vector2.new(input.Position.X, input.Position.Y) + guiInset
	end
	return UserInputService:GetMouseLocation()
end

local function isDocumentPointer(input): boolean -- 2 equivalent calls inferred from this helper
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

fn = function(state)
	local documentTap = state.documentTap
	if documentTap and documentTap.changedConnection then
		disconnect(documentTap.changedConnection) -- inferred equivalent call
	end
	state.documentTap = nil
end

local function finishDocumentTap(state, input)
	local documentTap = state.documentTap
	if not documentTap or documentTap.input ~= input or not isDocumentPointer(input) then -- inferred equivalent call
		return
	end

	if not documentTap.fired then
		local documentContents = state.documentContents
		local v = documentTap.startCanvas
			and documentContents
			and documentContents.Parent
			and documentContents.CanvasPosition ~= documentTap.startCanvas

		if
			(input.Position - documentTap.startPosition).Magnitude <= 12
			and os.clock() - documentTap.startClock <= 0.5
			and not v
		then
			documentTap.fired = true

			local zoomPoint, zoomNormal = documentViewportHit(
				state,
				documentViewportPosition(input), -- inferred equivalent call
				state.documentHeaderHeight
			)
			if zoomPoint then
				if state.zoomPoint then
					state.zoomPoint = nil
					state.zoomNormal = nil
				else
					state.zoomPoint = zoomPoint
					state.zoomNormal = zoomNormal
				end
			end
		end
	end
	fn(state)
end

local fn2
local fn3

local function createDocumentSurface(state): boolean
	local deviceScreen = findDeviceScreen(state.npc) -- inferred equivalent call
	if not deviceScreen then
		warn("[LobbyArchivistController] Archivist personalDevice.screen was not found")
		return false
	end
	state.screen = deviceScreen
	state.screenCanQuery = deviceScreen.CanQuery
	deviceScreen.CanQuery = true

	state.assets = Documents.GetAssetRoot()
	local authoredSurface = findAuthoredSurface(state.assets) -- inferred equivalent call
	state.hiddenSurfaceGuis = {}
	for _, surfaceGui in ipairs(deviceScreen:GetChildren()) do
		if surfaceGui:IsA("SurfaceGui") then
			state.hiddenSurfaceGuis[surfaceGui] = surfaceGui.Enabled
			surfaceGui.Enabled = false
		end
	end

	local lobbyArchivistDocuments = Instance.new("SurfaceGui")
	lobbyArchivistDocuments.Name = "LobbyArchivistDocuments"
	lobbyArchivistDocuments.Adornee = deviceScreen
	lobbyArchivistDocuments.Face = Enum.NormalId.Front
	lobbyArchivistDocuments.Active = true
	lobbyArchivistDocuments.LightInfluence = 0
	lobbyArchivistDocuments.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	lobbyArchivistDocuments.AlwaysOnTop = false
	pcall(function()
		lobbyArchivistDocuments.ResetOnSpawn = false
	end)
	if authoredSurface then
		lobbyArchivistDocuments.SizingMode = authoredSurface.SizingMode
		lobbyArchivistDocuments.CanvasSize = authoredSurface.CanvasSize
		lobbyArchivistDocuments.PixelsPerStud = authoredSurface.PixelsPerStud
	else
		lobbyArchivistDocuments.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		lobbyArchivistDocuments.CanvasSize = Vector2.new(1022, 1631)
	end
	lobbyArchivistDocuments.Parent = LocalPlayer:WaitForChild("PlayerGui")
	state.surfaceGui = lobbyArchivistDocuments

	local documents = type(state.deps.Data) == "table" and state.deps.Data.Documents or nil
	local clientState = Documents.ClientState
	state.scope = Fusion.scoped(Fusion)
	state.unlocked = state.scope:Value(
		cloneTable(type(clientState) == "table" and clientState.unlocked or documents and documents.Unlocked) -- inferred equivalent call
	)
	state.viewed = state.scope:Value(
		cloneTable(type(clientState) == "table" and clientState.viewed or documents and documents.Viewed) -- inferred equivalent call
	)
	Documents.ClientState = {
		unlocked = cloneTable(Fusion.peek(state.unlocked)), -- inferred equivalent call
		viewed = cloneTable(Fusion.peek(state.viewed)), -- inferred equivalent call
	}
	state.documentViewOpen = false
	state.documentContents = nil
	LobbyDocumentIndexUI({
		scope = state.scope,
		Parent = lobbyArchivistDocuments,
		Assets = state.assets,
		Unlocked = state.unlocked,
		Viewed = state.viewed,
		OnClose = function()
			fn3(state)
		end,
		OnViewed = function(key)
			if type(state.deps.Data) == "table" then
				if type(state.deps.Data.Documents) ~= "table" then
					state.deps.Data.Documents = {}
				end
				if type(state.deps.Data.Documents.Viewed) ~= "table" then
					state.deps.Data.Documents.Viewed = {}
				end
				state.deps.Data.Documents.Viewed[key] = true
			end
			local clientState = Documents.ClientState
			if type(clientState) ~= "table" then
				clientState = { unlocked = {}, viewed = {} }
				Documents.ClientState = clientState
			end
			clientState.viewed = cloneTable(clientState.viewed) -- inferred equivalent call
			clientState.viewed[key] = true
			state.deps.Net:FireServer("DocumentViewed", key)
		end,
		OnDocumentViewChanged = function(documentViewOpen)
			state.documentViewOpen = documentViewOpen
			if not documentViewOpen then
				fn(state)
				state.zoomPoint = nil
				state.zoomNormal = nil
			end
		end,
		OnDocumentContentsChanged = function(documentContents, documentHeaderHeight)
			state.documentContents = documentContents
			state.documentHeaderHeight = documentHeaderHeight
		end,
	})

	table.insert(
		state.documentConnections,
		UserInputService.InputBegan:Connect(function(input)
			if currentState ~= state or not state.documentViewOpen or not isDocumentPointer(input) then -- inferred equivalent call
				return
			elseif state.documentTap then
				return
			end

			local documentContents = state.documentContents
			local documentTap = {
				input = input,
				startPosition = input.Position,
				startClock = os.clock(),
				startCanvas =
					if documentContents and documentContents.Parent then documentContents.CanvasPosition else nil,
				fired = false,
			}
			state.documentTap = documentTap
			documentTap.changedConnection = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					finishDocumentTap(state, input)
				end
			end)
		end)
	)

	table.insert(
		state.documentConnections,
		UserInputService.InputEnded:Connect(function(input)
			finishDocumentTap(state, input)
		end)
	)

	table.insert(
		state.documentConnections,
		state.deps.Net.OnClientEvent:Connect(function(kind, p)
			if currentState ~= state then
				return
			elseif kind == "DocumentsSync" then
				updateDocumentValues(state, p)
			elseif kind == "DocumentUnlocked" and type(p) == "table" and type(p.id) == "string" then
				local tbl = cloneTable(Fusion.peek(state.unlocked)) -- inferred equivalent call
				tbl[p.id] = p.unlockedAt or os.time()
				state.unlocked:set(tbl)
				if type(state.deps.Data) == "table" then
					if type(state.deps.Data.Documents) ~= "table" then
						state.deps.Data.Documents = {}
					end
					state.deps.Data.Documents.Unlocked = cloneTable(tbl) -- inferred equivalent call
				end
				local clientState = Documents.ClientState
				if type(clientState) ~= "table" then
					clientState = { unlocked = {}, viewed = {} }
					Documents.ClientState = clientState
				end
				clientState.unlocked = cloneTable(tbl) -- inferred equivalent call
			end
		end)
	)

	local character = LocalPlayer.Character
	local elapsed = 0
	table.insert(
		state.documentConnections,
		RunService.Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed < 0.25 then
				return
			end
			elapsed = 0
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
			local position = getPosition(state.npc)
			if not humanoidRootPart or not humanoidRootPart:IsA("BasePart") or not position then
				fn2(state, "missing-subject")
			elseif (humanoidRootPart.Position - position).Magnitude > 15 then
				fn2(state, "walked-away")
			end
		end)
	)

	table.insert(
		state.documentConnections,
		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if
				not gameProcessed
				and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB)
			then
				fn3(state)
			end
		end)
	)

	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			table.insert(
				state.documentConnections,
				humanoid.Died:Connect(function()
					fn2(state, "player-died")
				end)
			)
		end
	end

	table.insert(
		state.documentConnections,
		LocalPlayer.CharacterRemoving:Connect(function(character2)
			if character2 == character then
				fn2(state, "character-removed")
			end
		end)
	)

	table.insert(
		state.documentConnections,
		state.npc.AncestryChanged:Connect(function(_, parent)
			if not parent then
				fn2(state, "npc-removed")
			end
		end)
	)

	table.insert(
		state.documentConnections,
		deviceScreen.AncestryChanged:Connect(function(_, parent)
			if not parent then
				fn2(state, "screen-removed")
			end
		end)
	)

	return true
end

local function fn4(state, kind: string)
	if state.finishing or state.aborting then
		return
	end
	cancelPendingSoundCue(state) -- inferred equivalent call
	state.finishing = true
	stopLookAt(state) -- inferred equivalent call
	task.spawn(function()
		if state.npc.Parent and kind ~= "player-died" and kind ~= "character-removed" then
			playAndWait(state, { { id = "rbxassetid://115126012482697", looped = false } }, nil, "ChairSlide") -- inferred equivalent call
		else
			stopAnimation(state) -- inferred equivalent call
		end
		destroyInteractionSounds(state)
		if currentState == state then
			currentState = nil
		end
	end)
end

fn2 = function(state, err)
	if currentState ~= state or state.aborting then
		return
	end
	state.aborting = true
	state.restoring = true
	if state.transitionGate then
		pcall(state.transitionGate.Fire, state.transitionGate, "aborted")
	end
	if state.session then
		pcall(state.session.Interrupt, state.session)
		state.session = nil
	end
	restoreCameraAndControls(state, false)
	destroyDocumentSurface(state)
	stopLookAt(state) -- inferred equivalent call
	stopAnimation(state) -- inferred equivalent call
	destroyInteractionSounds(state)
	LobbyDialogueController.FinishPresentation(state.deps)
	currentState = nil
	warn("[LobbyArchivistController] Archivist interaction aborted:", err)
end

fn3 = function(state)
	if currentState ~= state or state.restoring or state.phase ~= "documents" then
		return
	end
	state.restoring = true
	playSoundCue(state, "DeviceOff") -- inferred equivalent call
	if state.surfaceGui then
		state.surfaceGui.Active = false
	end

	task.spawn(function()
		restoreCameraAndControls(state, true)
		destroyDocumentSurface(state)
		if currentState ~= state or state.aborting then
			return
		end

		playAttentionTransition(state, "rbxassetid://79848930648990", 7)
		if currentState ~= state or state.aborting then
			return
		end

		state.restoring = false
		state.phase = "outro"
		local v = {
			npc = state.npc,
			tree = "ArchivistOutro",
		}
		local clone = table.clone(state.deps)
		clone.KeepPresentationOnInvoke = nil
		clone.OpenDocuments = nil
		clone.Values = { firstVisit = state.firstVisit }
		local session = LobbyDialogueController.Start(v, clone)
		state.session = session
		if not session then
			LobbyDialogueController.FinishPresentation(state.deps)
			fn4(state, "outro-failed")
			return
		end
		session.Finished:Once(function(p)
			state.session = nil
			if currentState == state and not state.aborting then
				fn4(state, p)
			end
		end)
	end)
end

local function openDocuments(state)
	if currentState ~= state or state.aborting or state.phase == "documents" then
		return
	end
	state.phase = "documents"
	if not createDocumentSurface(state) then
		LobbyDialogueController.FinishPresentation(state.deps)
		fn4(state, "missing-device")
		return
	end
	playSoundCue(state, "DeviceOn") -- inferred equivalent call

	replaceAnimation(state, {
		{ id = "rbxassetid://93499907283172", looped = false, hold = true },
	})
	stopLookAt(state) -- inferred equivalent call

	state.lookAtCleanup = state.director:StartLookAt(state.npc, LocalPlayer.Character)
	if not startDeviceCamera(state) then
		fn2(state, "camera-unavailable")
	end
end

function LobbyArchivistController.StartDialogue(p, deps)
	if type(p) ~= "table" or typeof(p.npc) ~= "Instance" or type(p.tree) ~= "string" then
		warn("[LobbyArchivistController] Ignored malformed dialogue payload")
		return nil
	end
	if currentState then
		if currentState.npc == p.npc then
			return currentState.session
		end
		fn2(currentState, "replaced")
	end

	serial += 1
	local state = {
		serial = serial,
		npc = p.npc,
		deps = deps,
		director = LobbyDialogueController.InitAnimations(),
		firstVisit = p.tree == "ArchivistIntro",
		phase = "transition",
		documentConnections = {},
	}
	currentState = state
	preloadSounds()
	createInteractionSounds(state)
	LobbyDialogueController.PreparePresentation(deps)
	playAttentionTransition(state, nil, nil, "ChairSlide", 0.7)
	if currentState ~= state or state.aborting then
		return nil
	end
	state.phase = "dialogue"

	local clone = table.clone(deps)
	clone.KeepPresentationOnInvoke = true
	function clone.OpenDocuments()
		local success, result = xpcall(openDocuments, debug.traceback, state)
		if not success then
			warn("[LobbyArchivistController] Failed to open the document index:", result)
			fn2(state, "open-failed")
		end
	end
	local session = LobbyDialogueController.Start(p, clone)
	state.session = session
	if not session then
		LobbyDialogueController.FinishPresentation(state.deps)
		fn4(state, "dialogue-failed")
		return nil
	end

	session.Finished:Once(function(kind)
		state.session = nil
		if currentState ~= state or state.aborting then
			return
		end
		if state.firstVisit and (kind == "completed" or kind == "invoked") and not state.introSeenSent then
			state.introSeenSent = true
			deps.Net:FireServer("ArchivistIntroSeen")
		end
		if kind == "invoked" then
			state.phase = "handoff"
			return
		end
		fn4(state, kind)
	end)
	return session
end

function LobbyArchivistController.IsArchivistPayload(p): boolean
	return type(p) == "table"
		and typeof(p.npc) == "Instance"
		and p.npc.Name == "Archivist"
		and type(p.tree) == "string"
		and string.sub(p.tree, 1, 9) == "Archivist"
end

function LobbyArchivistController.Abort()
	if currentState then
		fn2(currentState, "external-abort")
	end
end

function LobbyArchivistController.BindLifetime(instance)
	preloadSounds()
	if destroyingConnection then
		return
	end
	destroyingConnection = instance.Destroying:Connect(function()
		LobbyArchivistController.Abort()
		destroyingConnection:Disconnect()
		destroyingConnection = nil
	end)
end

return LobbyArchivistController