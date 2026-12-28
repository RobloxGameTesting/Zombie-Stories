local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)
local Signal = require(ReplicatedStorage.common:WaitForChild("Signal"))
local AvatarProvider = require(script:WaitForChild("AvatarProvider"))
local Config = require(script:WaitForChild("Config"))
local Theme = require(script.Parent:WaitForChild("Theme"))
local SoundCues = require(ReplicatedStorage.common.StoryData.SoundCues)
local SummaryMusic = require(script.Parent:WaitForChild("SummaryMusic"))

local MarauderLoading = {}
MarauderLoading.PresentingChanged = Signal.new()
local class = {}
class.__index = class

local LocalPlayer = Players.LocalPlayer
local dict = {}
local lastHasKey = false
local dict2 = {}
local dict3 = {}
local dict4 = {}
local animations
local heliPreloadSoundAssets
local sounds
local currentValue
local CameraShaker
local v

local function updatePresenting() -- 2 equivalent calls inferred from this helper
	local hasKey = next(dict) ~= nil
	if lastHasKey ~= hasKey then
		lastHasKey = hasKey
		MarauderLoading.PresentingChanged:Fire(lastHasKey)
	end
end

local list = {
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.Chat,
	Enum.CoreGuiType.EmotesMenu,
	Enum.CoreGuiType.Health,
	Enum.CoreGuiType.PlayerList,
}

local nameSet = {
	ControlHints = true,
	Menu = true,
	StaminaUI = true,
}

local nameSet2 = { TouchGui = true }

local nameSet3 = {
	MarauderLoadingScreen = true,
	MarauderLoadingSafeArea = true,
	MarauderLoadingExtractionCover = true,
	ZSTeleportCard = true,
}

local function getCameraShaker()
	if CameraShaker then
		return CameraShaker
	end
	CameraShaker = require(
		script.Parent.Parent:WaitForChild("Modules")
			:WaitForChild("Controllers")
			:WaitForChild("CameraController")
			:WaitForChild("CameraUtils")
			:WaitForChild("CameraShaker")
	)
	return CameraShaker
end

local function getWeaponController() -- 2 equivalent calls inferred from this helper
	if v ~= nil then
		return v ~= false and v or nil
	end

	local success, result = pcall(function()
		return require(
			script.Parent.Parent:WaitForChild("Modules"):WaitForChild("Controllers"):WaitForChild("WeaponController")
		)
	end)
	v = success and result or false
	return v ~= false and v or nil
end

local function getSeatedIdleAnimationAssets()
	if animations then
		return animations
	end

	animations = {}
	for i, animationId in ipairs(Config.SeatedIdleAnimations) do
		if type(animationId) == "string" and animationId ~= "" then
			local animation = Instance.new("Animation")
			animation.Name = "MarauderSeatedIdle" .. tostring(i)
			animation.AnimationId = animationId
			table.insert(animations, animation)
		end
	end
	return animations
end

local function buildSeatedIdleAssignments(seed, seatedIdleAssignmentCount, count)
	local random = Random.new(seed)
	local seatedIdleAssignments = table.create(count)
	local list = {}
	for i = 1, count do
		if #list == 0 then
			for j = 1, seatedIdleAssignmentCount do
				list[j] = j
			end
			for j = seatedIdleAssignmentCount, 2, -1 do
				local integer = random:NextInteger(1, j)
				list[j], list[integer] = list[integer], list[j]
			end
			if
				i > 1
				and seatedIdleAssignmentCount > 1
				and list[seatedIdleAssignmentCount] == seatedIdleAssignments[i - 1]
			then
				list[seatedIdleAssignmentCount], list[seatedIdleAssignmentCount - 1] = list[seatedIdleAssignmentCount - 1], list[seatedIdleAssignmentCount]
			end
		end
		seatedIdleAssignments[i] = table.remove(list)
	end
	return seatedIdleAssignments
end

local function getHeliPreloadSoundAssets()
	if heliPreloadSoundAssets then
		return heliPreloadSoundAssets
	end

	local marauderInteriorPreload = Instance.new("Sound")
	marauderInteriorPreload.Name = "MarauderInteriorPreload"
	marauderInteriorPreload.SoundId = Config.HeliInteriorSoundId
	local marauderEnginePreload = Instance.new("Sound")
	marauderEnginePreload.Name = "MarauderEnginePreload"
	marauderEnginePreload.SoundId = Config.HeliEngineSoundId
	local marauderPlayerReadyPreload = Instance.new("Sound")
	marauderPlayerReadyPreload.Name = "MarauderPlayerReadyPreload"
	marauderPlayerReadyPreload.SoundId = Config.StoryPlayerReadySoundId
	local marauderAllReadyPreload = Instance.new("Sound")
	marauderAllReadyPreload.Name = "MarauderAllReadyPreload"
	marauderAllReadyPreload.SoundId = Config.StoryAllReadySoundId
	heliPreloadSoundAssets = {
		marauderInteriorPreload,
		marauderEnginePreload,
		marauderPlayerReadyPreload,
		marauderAllReadyPreload,
	}
	return heliPreloadSoundAssets
end

local function getExtractionPreloadSoundAssets()
	if sounds then
		return sounds
	end
	sounds = {}
	for i, soundId in ipairs({
		Config.ExtractionCardHitSoundId,
		Config.ExtractionCardWhooshSoundId,
		Config.ExtractionCameraMoveSoundId,
		Config.ExtractionCountUpLoopSoundId,
		Config.ExtractionCountUpFinishSoundId,
		Config.ExtractionImpactSoundId,
	}) do
		if type(soundId) == "string" and soundId ~= "" then
			local sound = Instance.new("Sound")
			sound.Name = "MarauderExtractionPreload" .. tostring(i)
			sound.SoundId = soundId
			table.insert(sounds, sound)
		end
	end
	return sounds
end

local function getAnimator(humanoid) -- 1 equivalent call inferred from this helper
	if not humanoid or not humanoid:IsA("Humanoid") then
		return nil
	end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	return animator
end

local function finalizeArrivalCover(state) -- 3 equivalent calls inferred from this helper
	if state.cleaned then
		return
	end
	state.cleaned = true
	if currentValue == state then
		currentValue = nil
	end
	if state.tween then
		state.tween:Destroy()
	end
	if state.gui then
		state.gui:Destroy()
	end
end

local function dismissArrivalCover(p)
	local currentValue2 = currentValue
	if not currentValue2 or currentValue2.dismissing then
		return
	end
	currentValue2.dismissing = true

	local duration = math.max(tonumber(p) or Config.ArrivalFadeOutTime, 0)
	if duration <= 0 or not currentValue2.cover or not currentValue2.cover.Parent then
		finalizeArrivalCover(currentValue2) -- inferred equivalent call
		return
	end

	currentValue2.tween = TweenService:Create(
		currentValue2.cover,
		TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 1 }
	)
	currentValue2.tween:Play()
	task.delay(duration + 0.05, function()
		finalizeArrivalCover(currentValue2) -- inferred equivalent call
	end)
end

local function showArrivalCover(p)
	if currentValue and currentValue.gui and currentValue.gui.Parent then
		return currentValue.gui
	end
	if currentValue then
		finalizeArrivalCover(currentValue) -- inferred equivalent call
	end

	local marauderLoadingArrival = Instance.new("ScreenGui")
	marauderLoadingArrival.Name = "MarauderLoadingArrival"
	marauderLoadingArrival.DisplayOrder = 10003
	marauderLoadingArrival.IgnoreGuiInset = true
	marauderLoadingArrival.ScreenInsets = Enum.ScreenInsets.None
	marauderLoadingArrival.ResetOnSpawn = false
	marauderLoadingArrival.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = Color3.new(0, 0, 0)
	cover.BackgroundTransparency = 0
	cover.BorderSizePixel = 0
	cover.ZIndex = 1
	cover.Parent = marauderLoadingArrival
	marauderLoadingArrival.Parent = LocalPlayer:WaitForChild("PlayerGui")

	local v = {
		gui = marauderLoadingArrival,
		cover = cover,
	}
	currentValue = v
	local duration = math.max(tonumber(p) or Config.ArrivalFadeMaxHold, 0)
	task.delay(duration, function()
		if currentValue == v then
			warn("[MarauderLoading] Arrival cover watchdog elapsed; revealing with available assets")
			dismissArrivalCover(Config.ArrivalFadeOutTime)
		end
	end)
	return marauderLoadingArrival
end

local function clamp01(p): number -- 3 equivalent calls inferred from this helper
	return math.clamp(tonumber(p) or 0, 0, 1)
end

local function isCabinMode(mode): boolean -- 11 equivalent calls inferred from this helper
	return mode.mode == "Story" or mode.mode == "Extraction"
end

local function formatIntegerWithCommas(p)
	local text = string.reverse(tostring(p))
	local text2 = string.gsub(text, "(%d%d%d)", "%1,")
	local text3 = string.reverse(text2)
	text3 = string.gsub(text3, "^,", "")
	return text3
end

local function formatCommendationValue(id, p) -- 3 equivalent calls inferred from this helper
	local clamped = math.max(0, math.round(tonumber(p) or 0))
	local formattedInteger = formatIntegerWithCommas(clamped)
	if id == "DEADEYE" then
		return formattedInteger .. "%"
	end
	return formattedInteger
end

local function resolveCommendationName(entry)
	local name = entry.name
	if type(name) == "string" and string.match(name, "%S") then
		return name
	end

	local player = Players:GetPlayerByUserId(tonumber(entry.userId) or 0)
	if player then
		return player.DisplayName ~= "" and player.DisplayName or player.Name
	end

	return "UNKNOWN OPERATIVE"
end

local function addTextConstraint(scope, minTextSize, maxTextSize) -- 4 equivalent calls inferred from this helper
	return scope:New("UITextSizeConstraint")({
		MinTextSize = minTextSize,
		MaxTextSize = maxTextSize,
	})
end

local function getWorldCFrame(instance) -- 3 equivalent calls inferred from this helper
	if not instance then
		return nil
	end
	if instance:IsA("BasePart") then
		return instance.CFrame
	end
	if instance:IsA("Model") then
		local success, pivot = pcall(instance.GetPivot, instance)
		return success and pivot or nil
	end
	return nil
end

local function getMarauderTemplate()
	local marauderTemplate = script:FindFirstChild("MarauderTemplate") or script:FindFirstChild("Marauders")
	if marauderTemplate then
		return marauderTemplate
	end
	if script:FindFirstChild("Marauder01") then
		return script
	end
	for _, child in ipairs(script:GetChildren()) do
		if child:FindFirstChild("Marauder01") then
			return child
		end
	end
	return nil
end

local function findDoor(heli)
	local door
	local maxValue = -math.huge
	for _, descendant in ipairs(heli:GetDescendants()) do
		if descendant:IsA("BasePart") or descendant:IsA("Model") then
			local name = string.lower(descendant.Name)
			local v = 0
			if name == "door2" then
				v = 100
			elseif string.find(name, "interiordoor", 1, true) then
				v = 90
			elseif string.find(name, "doorway", 1, true) then
				v = 75
			elseif string.find(name, "door", 1, true) then
				v = 50
			end
			if v > 0 and v > maxValue and getWorldCFrame(descendant) then -- inferred equivalent call
				door = descendant
				maxValue = v
			end
		end
	end
	return door
end

local function createGradient(scope, value: number, value2: number)
	return scope:New("UIGradient")({
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, value),
			NumberSequenceKeypoint.new(1, value2),
		}),
	})
end

local function getMusicSoundGroup(): Instance? -- 1 equivalent call inferred from this helper
	local primary = SoundService:FindFirstChild("Primary")
	local music = primary and primary:FindFirstChild("Music")
	return music and music:IsA("SoundGroup") and music or nil
end

local function getEffectsSoundGroup(): Instance?
	local primary = SoundService:FindFirstChild("Primary")
	if not primary then
		return nil
	end
	for _, childName in ipairs({ "Interface", "SFX", "Effects" }) do
		local soundGroup = primary:FindFirstChild(childName)
		if soundGroup and soundGroup:IsA("SoundGroup") then
			return soundGroup
		end
	end
	return nil
end

function class:_connect(object, callback)
	local connection = object:Connect(callback)
	table.insert(self.connections, connection)
	return connection
end

function class:_capturePresentationState()
	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		self.cameraState = {
			cameraType = currentCamera.CameraType,
			cameraSubject = currentCamera.CameraSubject,
			cframe = currentCamera.CFrame,
			fieldOfView = currentCamera.FieldOfView,
		}
	end

	self.mouseState = {
		iconEnabled = UserInputService.MouseIconEnabled,
		behavior = UserInputService.MouseBehavior,
	}
	UserInputService.MouseIconEnabled = false
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default

	self.coreGuiState = {}
	for _, item in ipairs(list) do
		local success, coreGuiEnabled = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, item)
		if success then
			self.coreGuiState[item] = coreGuiEnabled
			pcall(StarterGui.SetCoreGuiEnabled, StarterGui, item, false)
		end
	end
	local success, core = pcall(StarterGui.GetCore, StarterGui, "TopbarEnabled")
	if success then
		self.topbarEnabled = core
		pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", false)
	end

	if self.mode == "Extraction" then
		self.weaponsSuppressed = true
		local weaponController = getWeaponController() -- inferred equivalent call
		if weaponController then
			pcall(weaponController.SetWeaponsEnabled, weaponController, false)
		end
	end
end

function class:_suppressLobbyScreenGuis()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local function suppress(screenGui)
		if not screenGui:IsA("ScreenGui") or self.suppressedScreenGuis[screenGui] ~= nil then
			return
		end
		if screenGui.Name == "SettingsGui" then
			return
		end
		local flag = true
		if nameSet2[screenGui.Name] ~= true then
			if self.mode == "Extraction" then
				flag = not nameSet3[screenGui.Name]
			else
				flag = self.mode == "Lobby" and nameSet[screenGui.Name] == true
			end
		end
		if not flag then
			return
		end

		self.suppressedScreenGuis[screenGui] = screenGui.Enabled
		screenGui.Enabled = false
		self:_connect(screenGui:GetPropertyChangedSignal("Enabled"), function()
			if not self.destroyed and screenGui.Parent and screenGui.Enabled then
				screenGui.Enabled = false
			end
		end)
	end

	for _, child in ipairs(playerGui:GetChildren()) do
		suppress(child)
	end
	self:_connect(playerGui.ChildAdded, suppress)
end

function class:_restoreSuppressedScreenGuis()
	for k, enabled in pairs(self.suppressedScreenGuis or {}) do
		if k.Parent then
			k.Enabled = enabled
		end
	end
	table.clear(self.suppressedScreenGuis)
end

function class:_restorePresentationState(kind: string)
	self:_restoreSuppressedScreenGuis()

	for coreGuiType, v in pairs(self.coreGuiState or {}) do
		if
			isCabinMode(self) -- inferred equivalent call
			and (
				coreGuiType == Enum.CoreGuiType.Backpack
				or coreGuiType == Enum.CoreGuiType.PlayerList
				or coreGuiType == Enum.CoreGuiType.EmotesMenu
			)
		then
			v = false
		end

		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, coreGuiType, v)
	end
	if self.topbarEnabled ~= nil then
		pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", self.topbarEnabled)
	end

	local isExtractionComplete = kind == "ExtractionComplete" or kind == "ServerStop"
	if kind == "LobbyComplete" or isExtractionComplete then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	else
		local mouseState = self.mouseState
		if mouseState then
			UserInputService.MouseBehavior = mouseState.behavior
			UserInputService.MouseIconEnabled = mouseState.iconEnabled
		end
	end

	local currentCamera = Workspace.CurrentCamera
	if currentCamera then
		local cameraState = self.cameraState
		local character = LocalPlayer and LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		currentCamera.CameraType = Enum.CameraType.Custom
		currentCamera.CameraSubject = humanoid or cameraState and cameraState.cameraSubject or nil
		if cameraState and cameraState.fieldOfView then
			currentCamera.FieldOfView = cameraState.fieldOfView
		end
		if kind ~= "LobbyComplete" and not isExtractionComplete and cameraState and cameraState.cframe then
			currentCamera.CFrame = cameraState.cframe
		end
	end

	if self.weaponsSuppressed then
		self.weaponsSuppressed = nil
		if not isExtractionComplete then
			task.spawn(function()
				local weaponController = getWeaponController() -- inferred equivalent call
				if weaponController then
					pcall(weaponController.SetWeaponsEnabled, weaponController, true)
				end
			end)
		end
	end
end

function class:_createInterface()
	local scope = Fusion.scoped(Fusion)
	self.scope = scope
	self.progressValue = scope:Value(0)
	self.statusText = scope:Value(self.mode == "Lobby" and "PREPARING TRANSPORT" or Config.StoryLoadingLabel)
	self.countText = self.mode == "Story" and scope:Value("0 / 1") or nil
	if self.mode == "Extraction" then
		self.commendationName = scope:Value("")
		self.commendationTitle = scope:Value("")
		self.commendationDescriptor = scope:Value("")
		self.commendationValue = scope:Value("")
	end
	local lobbyUISpring = LobbyUISpring(scope, self.progressValue, 18, 1)

	local frames = {
		scope:New("Frame")({
			Name = "TopVignette",
			Size = UDim2.fromScale(1, 0.32),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 2,
			[scope.Children] = { createGradient(scope, 0.18, 1) },
		}),
		scope:New("Frame")({
			Name = "BottomVignette",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, 0.42),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 2,
			[scope.Children] = { createGradient(scope, 1, 0.12) },
		}),
	}
	if self.mode == "Extraction" then
		self.extractionCover = scope:New("Frame")({
			Name = "ExtractionCover",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 30,
		})
	end
	local list = {}
	if self.mode == "Lobby" then
		table.insert(
			list,
			scope:New("TextLabel")({
				Name = "Tip",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -20),
				Size = UDim2.new(0.88, 0, 0, 30),
				BackgroundTransparency = 1,
				Font = Theme.Menu.Fonts.Body,
				Text = self.statusText,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = true,
				TextTransparency = 0.06,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 10,
				[scope.Children] = {
					addTextConstraint(scope, 12, 19), -- inferred equivalent call
					scope:New("UIStroke")({
						Color = Theme.Menu.HeaderStroke,
						Thickness = 1,
						Transparency = 0.3,
					}),
				},
			})
		)
	elseif self.mode == "Story" then
		table.insert(
			list,
			scope:New("Frame")({
				Name = "StoryStatus",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -18),
				Size = UDim2.new(0.88, 0, 0, 108),
				BackgroundTransparency = 1,
				ZIndex = 10,
				[scope.Children] = {
					scope:New("TextLabel")({
						Name = "Status",
						Size = UDim2.new(1, 0, 0, 40),
						BackgroundTransparency = 1,
						Font = Theme.Menu.Fonts.Header,
						Text = self.statusText,
						TextColor3 = Theme.Menu.Text,
						TextScaled = true,
						TextTransparency = 0.06,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = 10,
						[scope.Children] = {
							addTextConstraint(scope, 16, 32), -- inferred equivalent call
							scope:New("UIStroke")({
								Color = Theme.Menu.HeaderStroke,
								Thickness = 1,
								Transparency = 0.3,
							}),
						},
					}),
					scope:New("TextLabel")({
						Name = "Count",
						Position = UDim2.new(0, 0, 0, 40),
						Size = UDim2.new(1, 0, 0, 68),
						BackgroundTransparency = 1,
						Font = Theme.Menu.Fonts.Header,
						Text = self.countText,
						TextColor3 = Theme.Menu.Accent,
						TextScaled = true,
						TextTransparency = 0.02,
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = 10,
						[scope.Children] = {
							addTextConstraint(scope, 24, 50), -- inferred equivalent call
							scope:New("UIStroke")({
								Color = Theme.Menu.HeaderStroke,
								Thickness = 1,
								Transparency = 0.22,
							}),
						},
					}),
				},
			})
		)
	else
		local textLabel = scope:New("TextLabel")({
			Name = "PlayerName",
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			Font = Theme.Menu.Fonts.Header,
			Text = self.commendationName,
			TextColor3 = Theme.Menu.Text,
			TextScaled = true,
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 12,
			[scope.Children] = { addTextConstraint(scope, 12, 22) },
		})
		local textLabel2 = scope:New("TextLabel")({
			Name = "Title",
			Position = UDim2.new(0, 0, 0, 30),
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			Font = Theme.Menu.Fonts.Header,
			Text = self.commendationTitle,
			TextColor3 = Theme.Menu.Accent,
			TextScaled = true,
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 12,
			[scope.Children] = { addTextConstraint(scope, 17, 32) },
		})
		local textLabel3 = scope:New("TextLabel")({
			Name = "Descriptor",
			Position = UDim2.new(0, 0, 0, 74),
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			Font = Theme.Menu.Fonts.Body,
			Text = self.commendationDescriptor,
			TextColor3 = Theme.Menu.Text,
			TextScaled = true,
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 12,
			[scope.Children] = { addTextConstraint(scope, 12, 20) },
		})
		local uiScale = scope:New("UIScale")({
			Name = "CompletionPulse",
			Scale = 1,
		})
		local textLabel4 = scope:New("TextLabel")({
			Name = "Value",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Theme.Menu.Fonts.Header,
			Text = self.commendationValue,
			TextColor3 = Theme.Menu.AccentCyan,
			TextScaled = true,
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 12,
			[scope.Children] = { addTextConstraint(scope, 15, 28) },
		})
		local frame = scope:New("Frame")({
			Name = "ValueContainer",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 128),
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			ZIndex = 12,
			[scope.Children] = { uiScale, textLabel4 },
		})
		local canvasGroup = scope:New("CanvasGroup")({
			Name = "CommendationCard",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.88),
			Size = UDim2.new(0.56, 0, 0, 150),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			GroupTransparency = 1,
			ZIndex = 10,
			[scope.Children] = {
				textLabel,
				scope:New("UISizeConstraint")({
					MinSize = Vector2.new(280, 150),
					MaxSize = Vector2.new(760, 150),
				}),
				textLabel2,
				textLabel3,
				frame,
			},
		})
		local uiScale2 = scope:New("UIScale")({
			Name = "RevealScale",
			Scale = 1,
		})
		local canvasGroup2 = scope:New("CanvasGroup")({
			Name = "ExtractionBanner",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.2),
			Size = UDim2.new(0.7, 0, 0, 96),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			GroupTransparency = 1,
			ZIndex = 10,
			[scope.Children] = {
				uiScale2,
				scope:New("UISizeConstraint")({
					MinSize = Vector2.new(300, 96),
					MaxSize = Vector2.new(900, 96),
				}),
				scope:New("TextLabel")({
					Name = "Title",
					Size = UDim2.new(1, 0, 0, 58),
					BackgroundTransparency = 1,
					Font = Theme.Menu.Fonts.Header,
					Text = Config.ExtractionBannerTitle,
					TextColor3 = Theme.Menu.Text,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = 12,
					[scope.Children] = {
						addTextConstraint(scope, 24, 52), -- inferred equivalent call
						scope:New("UIStroke")({
							Color = Theme.Menu.HeaderStroke,
							Thickness = 1,
							Transparency = 0.3,
						}),
					},
				}),
				scope:New("Frame")({
					Name = "Rule",
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0, 62),
					Size = UDim2.new(0.42, 0, 0, 2),
					BackgroundColor3 = Theme.Menu.Accent,
					BorderSizePixel = 0,
					ZIndex = 12,
					[scope.Children] = {
						scope:New("UIGradient")({
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 1),
								NumberSequenceKeypoint.new(0.5, 0),
								NumberSequenceKeypoint.new(1, 1),
							}),
						}),
					},
				}),
				scope:New("TextLabel")({
					Name = "Subtitle",
					Position = UDim2.new(0, 0, 0, 70),
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					Font = Theme.Menu.Fonts.Body,
					Text = self.extractionBannerSubtitle or Config.ExtractionBannerSubtitle,
					TextColor3 = Theme.Menu.Accent,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = 12,
					[scope.Children] = { addTextConstraint(scope, 12, 20) },
				}),
			},
		})
		self.extractionBanner = canvasGroup2
		self.extractionBannerScale = uiScale2
		table.insert(list, canvasGroup2)
		self.commendationCard = canvasGroup
		self.commendationNameLabel = textLabel
		self.commendationTitleLabel = textLabel2
		self.commendationDescriptorLabel = textLabel3
		self.commendationValueLabel = textLabel4
		self.commendationValueScale = uiScale
		table.insert(list, canvasGroup)
	end
	if self.mode ~= "Extraction" then
		table.insert(
			frames,
			scope:New("Frame")({
				Name = "ProgressTrack",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 4),
				BackgroundColor3 = Theme.Menu.Border,
				BackgroundTransparency = 0.7,
				BorderSizePixel = 0,
				ZIndex = 20,
				[scope.Children] = {
					scope:New("Frame")({
						Name = "Fill",
						Size = scope:Computed(function(use)
							return UDim2.fromScale(clamp01(use(lobbyUISpring)), 1) -- inferred equivalent call
						end),
						BackgroundColor3 = Theme.Menu.Accent,
						BackgroundTransparency = 0.12,
						BorderSizePixel = 0,
						ZIndex = 21,
						[scope.Children] = {
							scope:New("UIGradient")({
								Color = ColorSequence.new(Theme.Menu.Accent, Theme.Menu.AccentCyan),
							}),
						},
					}),
				},
			})
		)
	end

	local text = isCabinMode(self) and "CanvasGroup" or "Frame" -- inferred equivalent call
	local interfaceRoot = scope:New(text)({
		Name = "Root",
		Size = UDim2.fromScale(1, 1),
		Active = true,
		BackgroundColor3 = Theme.Menu.PanelInset,
		BackgroundTransparency = 0.06,
		BorderSizePixel = 0,
		GroupTransparency = if isCabinMode(self) then 0 else nil, -- inferred equivalent call
		[scope.Children] = frames,
	})
	local safeRoot = scope:New(text)({
		Name = "SafeRoot",
		Size = UDim2.fromScale(1, 1),
		Active = true,
		BackgroundTransparency = 1,
		GroupTransparency = if isCabinMode(self) then 0 else nil, -- inferred equivalent call
		[scope.Children] = list,
	})

	local screenGui = scope:New("ScreenGui")({
		Name = "MarauderLoadingScreen",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		DisplayOrder = 10000,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		[scope.Children] = { interfaceRoot },
	})
	local screenGui2 = scope:New("ScreenGui")({
		Name = "MarauderLoadingSafeArea",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		DisplayOrder = 10001,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		[scope.Children] = { safeRoot },
	})
	local screenGui3
	if self.extractionCover then
		screenGui3 = scope:New("ScreenGui")({
			Name = "MarauderLoadingExtractionCover",
			Parent = LocalPlayer:WaitForChild("PlayerGui"),
			DisplayOrder = 10002,
			IgnoreGuiInset = true,
			ScreenInsets = Enum.ScreenInsets.None,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			[scope.Children] = { self.extractionCover },
		})
	end

	self.screenGui = screenGui
	self.safeGui = screenGui2
	self.coverGui = screenGui3
	self.interfaceRoot = interfaceRoot
	self.safeRoot = safeRoot
end

function class:_createMusic()
	local marauderLoadingMusic

	if self.mode == "Lobby" then
		marauderLoadingMusic = Instance.new("Sound")
		marauderLoadingMusic.Name = "MarauderLoadingMusic"
		marauderLoadingMusic.SoundId = Config.LoadingMusicSoundId
		marauderLoadingMusic.Looped = true
		marauderLoadingMusic.Volume = 0
		marauderLoadingMusic.SoundGroup = getMusicSoundGroup() -- inferred equivalent call
		marauderLoadingMusic.Parent = SoundService
		self.music = marauderLoadingMusic
		marauderLoadingMusic:Play()
		TweenService:Create(marauderLoadingMusic, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Volume = Config.LoadingMusicVolume,
		}):Play()
	end

	task.spawn(function()
		pcall(function()
			local marauderTemplate = getMarauderTemplate()
			local list = {}
			if marauderLoadingMusic then
				table.insert(list, marauderLoadingMusic)
			end
			if marauderTemplate then
				table.insert(list, marauderTemplate)
			end
			for _, seatedIdleAnimationAsset in ipairs(getSeatedIdleAnimationAssets()) do
				table.insert(list, seatedIdleAnimationAsset)
			end
			if isCabinMode(self) then -- inferred equivalent call
				for _, heliPreloadSoundAsset in ipairs(getHeliPreloadSoundAssets()) do
					table.insert(list, heliPreloadSoundAsset)
				end
			end
			if self.mode == "Extraction" then
				for _, extractionPreloadSoundAsset in ipairs(getExtractionPreloadSoundAssets()) do
					table.insert(list, extractionPreloadSoundAsset)
				end
			end
			if #list > 0 then
				ContentProvider:PreloadAsync(list)
			end
		end)
	end)
end

function class:_createExtractionSounds()
	if self.mode ~= "Extraction" then
		return
	end
	self.extractionSounds = {}
	for text, v in pairs({
		hit = { soundId = Config.ExtractionCardHitSoundId, volume = Config.ExtractionCardHitVolume },
		whoosh = { soundId = Config.ExtractionCardWhooshSoundId, volume = Config.ExtractionCardWhooshVolume },
		hydraulic = { soundId = Config.ExtractionCameraMoveSoundId, volume = Config.ExtractionCameraMoveVolume },
		count = {
			soundId = Config.ExtractionCountUpLoopSoundId,
			volume = Config.ExtractionCountUpLoopVolume,
			looped = true,
		},
		finish = {
			soundId = Config.ExtractionCountUpFinishSoundId,
			volume = Config.ExtractionCountUpFinishVolume,
		},
		impact = { soundId = Config.ExtractionImpactSoundId, volume = Config.ExtractionImpactVolume },
	}) do
		local soundId = v.soundId
		if type(soundId) == "string" and soundId ~= "" then
			local sound = Instance.new("Sound")
			sound.Name = "MarauderExtraction" .. string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
			sound.SoundId = soundId
			sound.Volume = v.volume
			sound.Looped = v.looped == true
			sound.SoundGroup = getEffectsSoundGroup()
			sound.Parent = SoundService
			self.extractionSounds[text] = sound
		end
	end
end

function class:_createStorySounds()
	if self.mode ~= "Story" then
		return
	end
	self.storySounds = {}
	for text, v in pairs({
		playerReady = { soundId = Config.StoryPlayerReadySoundId, volume = Config.StoryPlayerReadyVolume },
		allReady = { soundId = Config.StoryAllReadySoundId, volume = Config.StoryAllReadyVolume },
	}) do
		if type(v.soundId) == "string" and v.soundId ~= "" then
			local sound = Instance.new("Sound")
			sound.Name = "MarauderStory" .. string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
			sound.SoundId = v.soundId
			sound.Volume = v.volume
			sound.SoundGroup = getEffectsSoundGroup()
			sound.Parent = SoundService
			self.storySounds[text] = sound
		end
	end
end

function class:_playExtractionSound(key)
	local extractionSound = self.extractionSounds and self.extractionSounds[key]
	if extractionSound then
		extractionSound.TimePosition = 0
		extractionSound:Play()
	end
end

function class:_stopExtractionSound(key)
	local extractionSound = self.extractionSounds and self.extractionSounds[key]
	if extractionSound then
		extractionSound:Stop()
	end
end

function class:_playStorySound(key)
	local storySound = self.storySounds and self.storySounds[key]
	if storySound then
		storySound.TimePosition = 0
		storySound:Play()
	end
end

function class:_buildSeatFrames(body, localCFrame, localCFrame2)
	local position = localCFrame and localCFrame.Position or Config.FallbackSeatPosition
	if math.abs(position.X) < 1.5 then
		position = Vector3.new(Config.FallbackSeatPosition.X, position.Y, position.Z)
	end
	local localCFramePosition = localCFrame2 and localCFrame2.Position or Config.FallbackDoorPosition
	local z = if localCFramePosition.Z >= position.Z then -1 else 1
	self.seatFrames = {}

	for i, passengerSlot in ipairs(Config.PassengerSlots) do
		local x = position.X * passengerSlot.X
		local z2 = position.Z + z * Config.SeatSpacing * passengerSlot.Y
		local vector3 = Vector3.new(x, position.Y, z2)
		local worldPoint = body.CFrame:PointToWorldSpace(vector3)
		local cframeWorldPoint = body.CFrame:PointToWorldSpace(Vector3.new(0, position.Y, z2))
		self.seatFrames[i] = CFrame.lookAt(worldPoint, cframeWorldPoint, body.CFrame.UpVector)
	end

	local seatFrame = self.seatFrames[Config.LobbySeatIndex]
	local seatFramePosition = seatFrame.Position
	local worldPoint = body.CFrame:PointToWorldSpace(Vector3.new(0, position.Y, position.Z))
	local difference = worldPoint - seatFramePosition
	local v = if difference.Magnitude < 0.1 then body.CFrame.RightVector else difference.Unit

	local worldVector = body.CFrame:VectorToWorldSpace(Vector3.new(0, 0, z))
	local upVector = body.CFrame.UpVector
	local cframeWorldPoint = body.CFrame:PointToWorldSpace(localCFramePosition)

	local position2 = seatFramePosition
		+ v * Config.LobbyCameraAisleOffset
		+ worldVector * Config.LobbyCameraLongitudinalOffset
		+ upVector * Config.LobbyCameraHeight
	local position3 = seatFramePosition + upVector * 0.7
	local sum = cframeWorldPoint + upVector * 0.4
	local target = position3:Lerp(sum, Config.LobbyDoorCompositionWeight)
	self.lobbyCameraCFrame = CFrame.lookAt(position2, target, upVector)

	local vector3 = Vector3.new(
		Config.StoryCameraLateralOffset,
		position.Y + Config.StoryCameraHeight,
		position.Z - z * Config.StoryCameraLongitudinalOffset
	)

	local vector3_2 = Vector3.new(
		0,
		position.Y + Config.StoryCameraTargetHeight,
		position.Z + z * Config.SeatSpacing * Config.StoryCameraTargetRow
	)

	self.storyCameraCFrame = CFrame.lookAt(
		body.CFrame:PointToWorldSpace(vector3),
		body.CFrame:PointToWorldSpace(vector3_2),
		upVector
	)

	local vector3_3 = Vector3.new(
		Config.ExtractionWideCameraLateralOffset,
		position.Y + Config.ExtractionWideCameraHeight,
		position.Z - z * Config.ExtractionWideCameraLongitudinalOffset
	)

	local vector3_4 = Vector3.new(
		0,
		position.Y + Config.ExtractionWideCameraTargetHeight,
		position.Z + z * Config.SeatSpacing * Config.ExtractionWideCameraTargetRow
	)

	self.extractionWideCameraCFrame = CFrame.lookAt(
		body.CFrame:PointToWorldSpace(vector3_3),
		body.CFrame:PointToWorldSpace(vector3_4),
		upVector
	)
	self.cabinUpVector = upVector
end

function class:_getSpotlightCFrame(seatIndex)
	local seatFrame = self.seatFrames and self.seatFrames[seatIndex]
	if not seatFrame then
		return self.extractionWideCameraCFrame or self.storyCameraCFrame
	end
	local cabinUpVector = self.cabinUpVector or Vector3.yAxis
	local target = seatFrame.Position + cabinUpVector * 0.82
	local v = seatFrame.LookVector * Config.ExtractionSpotlightDistance
	local x = Config.PassengerSlots[seatIndex] and Config.PassengerSlots[seatIndex].X or 1
	v = CFrame.fromAxisAngle(cabinUpVector, Config.ExtractionSpotlightYaw * x):VectorToWorldSpace(v)
	local position = target + v + cabinUpVector * Config.ExtractionSpotlightHeight
	return CFrame.lookAt(position, target, cabinUpVector)
end

function class:_dismissArrivalCover(p)
	if isCabinMode(self) then -- inferred equivalent call
		dismissArrivalCover(p)
	end
end

function class:_startHeliAudioFadeIn(duration, lo, hi)
	if not isCabinMode(self) or self.destroyed or self.heliAudioFadingIn or self.storyDepartureFading then -- inferred equivalent call
		return
	end
	self.heliAudioFadingIn = true
	duration = math.max(tonumber(duration) or Config.HeliAudioFadeIn, 0)

	local tweenInfo = TweenInfo.new(duration, lo or Enum.EasingStyle.Quad, hi or Enum.EasingDirection.Out)
	for _, instance in ipairs(self.heliSounds or {}) do
		if instance.Parent then
			if not instance.IsPlaying then
				instance:Play()
			end
			TweenService:Create(instance, tweenInfo, { Volume = self.heliSoundVolumes[instance] or 0 }):Play()
		end
	end
end

function class:_isHeliAudioReady(): boolean
	local heliSounds = self.heliSounds or {}
	if #heliSounds < 2 then
		return false
	end
	for _, heliSound in ipairs(heliSounds) do
		if not heliSound.Parent or not heliSound.IsLoaded then
			return false
		end
	end
	return true
end

function class:_getStoryRevealAvatarState()
	local v = 1
	if self.loadingStatus then
		v = math.max(math.floor(tonumber(self.loadingStatus:GetAttribute("ExpectedPlayers")) or 0), 1)
	end

	local storyFoldersByIndex = {}
	local count = 0
	local count2 = 0
	for k, storyFolder in pairs(self.storyFolders or {}) do
		if k.Parent then
			count += 1
			storyFoldersByIndex[storyFolder.index] = storyFolder
			if storyFolder.index <= #Config.PassengerSlots then
				count2 += 1
			end
		end
	end

	v = math.min(#Config.PassengerSlots, math.max(v, count))

	local count3 = 0
	local models = {}
	local texts = {}
	for i = 1, #Config.PassengerSlots do
		local storyFolder = storyFoldersByIndex[i]
		if storyFolder then
			local avatar = self.avatars[i]

			local v2 = avatar
				and avatar.loading ~= true
				and avatar.userId == storyFolder.userId
				and avatar.model
				and avatar.model.Parent == self.avatarFolder
			if v2 then
				count3 += 1
				table.insert(models, avatar.model)
				table.insert(
					texts,
					string.format("%d:%d:%d", i, self.avatarGenerations[i] or 0, storyFolder.userId or 0)
				)
			end
		end
	end

	return v <= count and count2 <= count3, table.concat(texts, "|"), models, count3, v
end

function class:_beginStoryBasePreload()
	if self.mode ~= "Story" or self.destroyed or self.storyBasePreloadStarted then
		return
	end
	self.storyBasePreloadStarted = true
	self.storyBasePreloadFinished = false

	local list = {}
	if self.scene then
		table.insert(list, self.scene)
	end
	for _, heliSound in ipairs(self.heliSounds or {}) do
		table.insert(list, heliSound)
	end

	task.spawn(function()
		local success, result = pcall(function()
			if #list > 0 then
				ContentProvider:PreloadAsync(list)
			end
		end)
		if self.destroyed then
			return
		end
		self.storyBasePreloadFinished = true
		self.storyBasePreloadSucceeded = success
		local state = self
		state.storyBasePreloadError = tostring(result)
	end)
end

function class:_beginStoryAvatarPreload(storyAvatarPreloadSignature, contentIds)
	if self.destroyed or self.storyAvatarPreloadSignature == storyAvatarPreloadSignature then
		return
	end
	self.storyAvatarPreloadGeneration = (self.storyAvatarPreloadGeneration or 0) + 1
	local storyAvatarPreloadGeneration = self.storyAvatarPreloadGeneration
	self.storyAvatarPreloadSignature = storyAvatarPreloadSignature
	self.storyAvatarPreloadFinished = false
	self.storyAvatarPreloadSucceeded = false

	task.spawn(function()
		local success, result = pcall(function()
			if #contentIds > 0 then
				ContentProvider:PreloadAsync(contentIds)
			end
		end)
		if self.destroyed or self.storyAvatarPreloadGeneration ~= storyAvatarPreloadGeneration then
			return
		end
		self.storyAvatarPreloadFinished = true
		self.storyAvatarPreloadSucceeded = success
		local state = self
		state.storyAvatarPreloadError = tostring(result)
	end)
end

function class:_waitForStoryRevealReady(): boolean
	if self.mode ~= "Story" then
		return true
	end

	self:_beginStoryBasePreload()
	local endTime = os.clock() + math.max(tonumber(Config.StoryRevealReadyTimeout) or 0, 0)

	local v
	local count, v2, heliAudioReady
	repeat
		local storyRevealAvatarState, storyAvatarPreloadSignature, models
		storyRevealAvatarState, storyAvatarPreloadSignature, models, count, v2 = self:_getStoryRevealAvatarState()
		if storyRevealAvatarState then
			self:_beginStoryAvatarPreload(storyAvatarPreloadSignature, models)
		end
		heliAudioReady = self:_isHeliAudioReady()
		local storyBasePreloadSucceeded = self.storyBasePreloadFinished and self.storyBasePreloadSucceeded

		local storyAvatarPreloadSucceeded = storyRevealAvatarState
			and self.storyAvatarPreloadSignature == storyAvatarPreloadSignature
			and self.storyAvatarPreloadFinished
			and self.storyAvatarPreloadSucceeded
		if storyBasePreloadSucceeded and storyAvatarPreloadSucceeded and heliAudioReady then
			v = v or os.clock()
			if os.clock() - v >= Config.StoryRevealReadyStableTime then
				return true
			end
		else
			v = nil
		end
		RunService.Heartbeat:Wait()
	until self.destroyed or os.clock() >= endTime

	if not self.destroyed then
		warn(
			string.format(
				"[MarauderLoading] Story reveal readiness timed out (avatars=%d/%d, sceneAssets=%s, avatarAssets=%s, heliAudio=%s); revealing with available assets%s%s",
				count,
				v2,
				tostring(self.storyBasePreloadFinished and self.storyBasePreloadSucceeded == true),
				tostring(self.storyAvatarPreloadFinished and self.storyAvatarPreloadSucceeded == true),
				tostring(heliAudioReady),
				self.storyBasePreloadError and "; scene preload error=" .. self.storyBasePreloadError or "",
				self.storyAvatarPreloadError and "; avatar preload error=" .. self.storyAvatarPreloadError or ""
			)
		)
	end
	return false
end

function class:_waitForExtractionAvatarReady(): boolean
	if self.mode ~= "Extraction" then
		return true
	end

	local count = 0
	for _ in pairs(self.extractionAvatarSeats or {}) do
		count += 1
	end
	if count == 0 then
		return true
	end

	local endTime = os.clock() + math.max(tonumber(Config.ExtractionAvatarReadyTimeout) or 0, 0)

	local v
	local count2
	repeat
		count2 = 0
		for k in pairs(self.extractionAvatarSeats) do
			local avatar = self.avatars[k]
			local v2 = avatar and avatar.loading ~= true and avatar.model and avatar.model.Parent == self.avatarFolder
			if v2 then
				count2 += 1
			end
		end

		if count2 >= count then
			v = v or os.clock()
			if os.clock() - v >= Config.StoryRevealReadyStableTime then
				return true
			end
		else
			v = nil
		end
		RunService.Heartbeat:Wait()
	until self.destroyed or os.clock() >= endTime

	if not self.destroyed then
		warn(
			string.format(
				"[MarauderLoading] Extraction avatar readiness timed out (avatars=%d/%d); revealing with available avatars",
				count2,
				count
			)
		)
	end
	return false
end

function class:_revealStoryScene()
	if self.destroyed or self.storySceneRevealed then
		return
	end
	self.storySceneRevealed = true
	local arrivalFadeOutTime = Config.ArrivalFadeOutTime
	self:_startHeliAudioFadeIn(arrivalFadeOutTime)
	self:_dismissArrivalCover(arrivalFadeOutTime)
end

function class:_createHeliAudio(parent)
	if not isCabinMode(self) or self.destroyed or not parent or not parent.Parent then -- inferred equivalent call
		return
	end

	local effectsSoundGroup = getEffectsSoundGroup()
	local heliVolumeScale
	if self.mode == "Extraction" then
		heliVolumeScale = Config.ExtractionHeliVolumeScale
	else
		heliVolumeScale = Config.DeploymentHeliVolumeScale
	end
	local list = {
		{
			name = "MarauderInterior",
			soundId = Config.HeliInteriorSoundId,
			volume = Config.HeliInteriorVolume,
		},
		{
			name = "MarauderEngine",
			soundId = Config.HeliEngineSoundId,
			volume = Config.HeliEngineVolume,
		},
	}
	self.heliSounds = self.heliSounds or {}
	self.heliSoundVolumes = self.heliSoundVolumes or {}
	for _, item in ipairs(list) do
		local sound = Instance.new("Sound")
		sound.Name = item.name
		sound.SoundId = item.soundId
		sound.Looped = true
		sound.Volume = 0
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = Config.HeliAudioMinDistance
		sound.RollOffMaxDistance = Config.HeliAudioMaxDistance
		sound.SoundGroup = effectsSoundGroup
		sound.Parent = parent
		table.insert(self.heliSounds, sound)
		self.heliSoundVolumes[sound] = item.volume * heliVolumeScale

		sound:Play()
	end
	if self.mode == "Extraction" then
		self:_startHeliAudioFadeIn(Config.ExtractionHeliAudioFadeIn, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	end
end

function class:_startStoryCameraShake()
	if not isCabinMode(self) or self.destroyed or self.cameraShaker then -- inferred equivalent call
		return
	end

	local storyCameraShake = Config.StoryCameraShake
	local cameraShaker = getCameraShaker()
	self.cameraShaker = cameraShaker.new(
		Enum.RenderPriority.Camera.Value,
		(self.renderStepName or "MarauderLoading_Cabin") .. "_Shake"
	)
	self.cameraShake = self.cameraShaker:StartShake(
		storyCameraShake.Magnitude,
		storyCameraShake.Roughness,
		storyCameraShake.FadeIn,
		storyCameraShake.PositionInfluence,
		storyCameraShake.RotationInfluence
	)
end

function class:_fadeStoryInterface(duration)
	if not isCabinMode(self) or self.storyInterfaceFading then -- inferred equivalent call
		return
	end
	self.storyInterfaceFading = true
	for _, canvasGroup in ipairs({ self.interfaceRoot, self.safeRoot }) do
		if canvasGroup and canvasGroup:IsA("CanvasGroup") then
			TweenService:Create(canvasGroup, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
				GroupTransparency = 1,
			}):Play()
		end
	end
	for _, avatar in pairs(self.avatars or {}) do
		local readyLabel = avatar.readyLabel
		if readyLabel and readyLabel.Parent then
			TweenService:Create(readyLabel, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
				TextTransparency = 1,
			}):Play()
		end
		local readyStroke = avatar.readyStroke
		if readyStroke and readyStroke.Parent then
			TweenService:Create(readyStroke, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
				Transparency = 1,
			}):Play()
		end
	end
end

function class:_fadeHeliAudio(duration)
	duration = math.max(tonumber(duration) or Config.HeliAudioFadeOut, 0)
	for _, instance in ipairs(self.heliSounds or {}) do
		if instance.Parent then
			TweenService:Create(instance, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
				Volume = 0,
			}):Play()
		end
	end
end

function class:_startStoryDepartureFade()
	if not isCabinMode(self) or self.storyDepartureFading then -- inferred equivalent call
		return
	end
	self.storyDepartureFading = true
	if self.mode == "Extraction" then
		self:_fadeStoryInterface(Config.HeliAudioFadeOut)
		self:_fadeHeliAudio(Config.ExtractionHeliAudioFadeOut)
		SummaryMusic.Start(Config.ExtractionSummaryMusicFadeIn)
		return
	end
	self:_fadeStoryInterface(Config.StoryUIFadeTime)
	self:_fadeHeliAudio(Config.StoryUIFadeTime)
end

function class:_prepareScene()
	local marauderTemplate = getMarauderTemplate()
	if not marauderTemplate then
		local endTime = os.clock() + 8
		repeat
			task.wait(0.1)
			marauderTemplate = getMarauderTemplate()
		until marauderTemplate or self.destroyed or os.clock() >= endTime
	end
	if not marauderTemplate or self.destroyed then
		warn("[MarauderLoading] MarauderTemplate is unavailable; using the UI fallback")
		dict4[self.mode] = true
		self:_dismissArrivalCover()
		return
	end

	local model = marauderTemplate:FindFirstChild("Marauder01")
	if not model and marauderTemplate:IsA("Model") then
		model = marauderTemplate
	end
	if not model or not model:IsA("Model") then
		warn("[MarauderLoading] Marauder01 is missing from the template")
		dict4[self.mode] = true
		self:_dismissArrivalCover()
		return
	end

	local marauderLoadingScene = model:Clone()
	marauderLoadingScene.Name = "MarauderLoadingScene"
	local heli = marauderLoadingScene:FindFirstChild("Heli")
	local body = heli and heli:FindFirstChild("Body")
	if not (heli and heli:IsA("Model") and body and body:IsA("BasePart")) then
		marauderLoadingScene:Destroy()
		warn("[MarauderLoading] The source model has no Heli.Body")
		dict4[self.mode] = true
		self:_dismissArrivalCover()
		return
	end

	local player = marauderLoadingScene:FindFirstChild("Player")
	local worldCFrame = getWorldCFrame(player) -- inferred equivalent call
	local localCFrame = worldCFrame and body.CFrame:ToObjectSpace(worldCFrame) or nil
	if player and player:IsA("Model") then
		self.placeholderFallback = player:Clone()
	end
	local door = findDoor(heli)
	local worldCFrame2 = getWorldCFrame(door) -- inferred equivalent call

	local cframeLocalCFrame = worldCFrame2 and body.CFrame:ToObjectSpace(worldCFrame2) or nil

	for _, childName in ipairs({ "Player", "2nd", "3rd" }) do
		local child = marauderLoadingScene:FindFirstChild(childName)
		if child then
			child:Destroy()
		end
	end
	for _, descendant in ipairs(marauderLoadingScene:GetDescendants()) do
		if
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("AnimationController")
			or descendant:IsA("Animator")
			or descendant:IsA("Sound")
		then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.Massless = true
		end
	end

	marauderLoadingScene.Parent = Workspace
	marauderLoadingScene:PivotTo(Config.SceneOrigin)
	self.scene = marauderLoadingScene
	self.avatarFolder = Instance.new("Folder")
	self.avatarFolder.Name = "Passengers"
	self.avatarFolder.Parent = marauderLoadingScene

	local marauderLoadingRedFill = Instance.new("PointLight")
	marauderLoadingRedFill.Name = "MarauderLoadingRedFill"
	marauderLoadingRedFill.Color = Color3.fromRGB(255, 54, 32)
	marauderLoadingRedFill.Brightness = 0.7
	marauderLoadingRedFill.Range = 24
	marauderLoadingRedFill.Shadows = false
	marauderLoadingRedFill.Parent = body
	local marauderLoadingSoftFill = Instance.new("PointLight")
	marauderLoadingSoftFill.Name = "MarauderLoadingSoftFill"
	marauderLoadingSoftFill.Color = Color3.fromRGB(255, 196, 160)
	marauderLoadingSoftFill.Brightness = 0.32
	marauderLoadingSoftFill.Range = 17
	marauderLoadingSoftFill.Shadows = false
	marauderLoadingSoftFill.Parent = body

	local heliBody = heli:FindFirstChild("Body")
	self:_buildSeatFrames(heliBody, localCFrame, cframeLocalCFrame)
	if self.mode == "Lobby" then
		self.baseCameraCFrame = self.lobbyCameraCFrame
		self.fieldOfView = Config.LobbyFieldOfView
	elseif self.mode == "Extraction" then
		self.baseCameraCFrame = self.extractionWideCameraCFrame
		self.fieldOfView = Config.ExtractionWideFieldOfView
	else
		self.baseCameraCFrame = self.storyCameraCFrame
		self.fieldOfView = Config.StoryFieldOfView
	end

	if self.mode == "Lobby" then
		self:_spawnAvatar(LocalPlayer.UserId, LocalPlayer.Name, Config.LobbySeatIndex, true)
	else
		for i = 1, 6 do
			local pendingAvatarEntry = self.pendingAvatarEntries[i]
			if pendingAvatarEntry then
				self:_spawnAvatar(pendingAvatarEntry.userId, pendingAvatarEntry.name, i, pendingAvatarEntry.ready)
			end
		end
	end
	self:_createHeliAudio(heliBody)
	self:_startStoryCameraShake()
	if self.interfaceRoot and self.interfaceRoot.Parent then
		TweenService:Create(
			self.interfaceRoot,
			TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 0.76 }
		):Play()
	end

	if self.mode == "Story" then
		self:_waitForStoryRevealReady()
		self:_revealStoryScene()
	elseif self.mode == "Extraction" then
		self:_waitForExtractionAvatarReady()
		self:_dismissArrivalCover()
	else
		self:_dismissArrivalCover()
	end

	dict4[self.mode] = true
end

local function findMotor(model, childName): Instance? -- 6 equivalent calls inferred from this helper
	local motor6D = model:FindFirstChild(childName, true)
	return motor6D and motor6D:IsA("Motor6D") and motor6D or nil
end

local function stopIdleTrack(avatar) -- 3 equivalent calls inferred from this helper
	local idleTrack = avatar and avatar.idleTrack
	if not idleTrack then
		return
	end
	pcall(function()
		idleTrack:Stop(Config.SeatedIdleFadeTime)
		idleTrack:Destroy()
	end)
	avatar.idleTrack = nil
end

local function applyReadyTag(p, ready) -- 2 equivalent calls inferred from this helper
	local readyLabel = p and p.readyLabel
	if not readyLabel or not readyLabel.Parent then
		return
	end
	readyLabel.Text = if ready then Config.StoryReadyTagReadyText else Config.StoryReadyTagNotReadyText
	readyLabel.TextColor3 = if ready then Config.StoryReadyTagReadyColor else Config.StoryReadyTagNotReadyColor
end

local function applyFallbackSeatedPose(data)
	if data.rightHip then
		data.rightHip.C0 = data.rightHip.C0 * CFrame.Angles(math.rad(-78), 0, math.rad(4))
	end
	if data.leftHip then
		data.leftHip.C0 = data.leftHip.C0 * CFrame.Angles(math.rad(-78), 0, math.rad(-4))
	end
	if data.rightShoulder then
		data.rightShoulder.C0 = data.rightShoulder.C0 * CFrame.Angles(math.rad(8), 0, math.rad(7))
	end
	if data.leftShoulder then
		data.leftShoulder.C0 = data.leftShoulder.C0 * CFrame.Angles(math.rad(8), 0, math.rad(-7))
	end
	if data.rootJoint then
		data.rootJoint.C0 = data.rootJoint.C0 * CFrame.Angles(math.rad(-5), 0, 0)
	end
end

function class:_playSeatedIdle(state, seatIndex): boolean
	local seatedIdleAnimationAssets = getSeatedIdleAnimationAssets()
	if #seatedIdleAnimationAssets == 0 or not state.animator then
		return false
	end

	local random = Random.new(((self.seatedIdleSeed or 0) + seatIndex * 104729) % 2147483647)
	local seatedIdleAssignment = self:_getSeatedIdleAssignment(seatIndex, #seatedIdleAnimationAssets)
	local seatedIdleAnimationAsset = seatedIdleAnimationAssets[seatedIdleAssignment]
	local track
	local success, result = pcall(function()
		track = state.animator:LoadAnimation(seatedIdleAnimationAsset)
	end)
	if success and track then
		local endTime = os.clock() + 2

		while
			not self.destroyed
			and self.avatarGenerations[seatIndex] == state.generation
			and state.model.Parent
			and track.Length <= 0
			and os.clock() < endTime
		do
			task.wait()
		end
		if self.destroyed or self.avatarGenerations[seatIndex] ~= state.generation or not state.model.Parent then
			success = false
			result = "avatar preparation was superseded"
		elseif track.Length <= 0 then
			success = false
			result = "animation asset did not load"
		end
	end
	if not success or not track then
		if track then
			track:Destroy()
		end
		if result ~= "avatar preparation was superseded" then
			warn(
				"[MarauderLoading] Could not load seated idle " .. seatedIdleAnimationAsset.Name .. ": "
					.. tostring(result)
			)
		end
		return false
	end

	local success2, result2 = pcall(function()
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = true
		track:Play(Config.SeatedIdleFadeTime)
		track:AdjustSpeed(1 + random:NextNumber(-Config.SeatedIdleSpeedJitter, Config.SeatedIdleSpeedJitter))
		track.TimePosition = random:NextNumber(0, track.Length)
	end)
	if not success2 then
		pcall(function()
			track:Stop(0)
			track:Destroy()
		end)
		warn(
			"[MarauderLoading] Could not play seated idle " .. seatedIdleAnimationAsset.Name .. ": "
				.. tostring(result2)
		)
		return false
	end

	state.idleTrack = track
	return true
end

function class:_getSeatedIdleAssignment(seatIndex, seatedIdleAssignmentCount)
	if not self.seatedIdleAssignments or self.seatedIdleAssignmentCount ~= seatedIdleAssignmentCount then
		self.seatedIdleAssignments = buildSeatedIdleAssignments(
			self.seatedIdleSeed or 0,
			seatedIdleAssignmentCount,
			#Config.PassengerSlots
		)
		self.seatedIdleAssignmentCount = seatedIdleAssignmentCount
	end
	return self.seatedIdleAssignments[seatIndex] or 1
end

function class:_createReadyTag(state)
	if self.mode ~= "Story" then
		return
	end

	local model = state.model
	local torso = model:FindFirstChild("Torso")
		or model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("Head")
		or model.PrimaryPart
	if not torso or not torso:IsA("BasePart") then
		return
	end

	local marauderLoadingReadyTag = Instance.new("BillboardGui")
	marauderLoadingReadyTag.Name = "MarauderLoadingReadyTag"
	marauderLoadingReadyTag.Adornee = torso
	marauderLoadingReadyTag.AlwaysOnTop = true
	marauderLoadingReadyTag.LightInfluence = 0
	marauderLoadingReadyTag.Size = Config.StoryReadyTagSize
	marauderLoadingReadyTag.StudsOffsetWorldSpace = Config.StoryReadyTagStudsOffset
	marauderLoadingReadyTag.MaxDistance = Config.StoryReadyTagMaxDistance
	marauderLoadingReadyTag.Parent = torso

	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.Size = UDim2.fromScale(1, 1)
	status.BackgroundTransparency = 1
	status.Font = Config.StoryReadyTagFont
	status.Text = Config.StoryReadyTagNotReadyText
	status.TextColor3 = Config.StoryReadyTagNotReadyColor
	status.TextScaled = true
	status.TextWrapped = false
	status.TextXAlignment = Enum.TextXAlignment.Center
	status.Parent = marauderLoadingReadyTag

	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = Config.StoryReadyTagMaxTextSize
	uiTextSizeConstraint.Parent = status

	local uiStroke = Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	uiStroke.Color = Config.StoryReadyTagStrokeColor
	uiStroke.Thickness = Config.StoryReadyTagStrokeThickness
	uiStroke.Parent = status
	if self.storyInterfaceFading then
		status.TextTransparency = 1
		uiStroke.Transparency = 1
	end

	state.readyTag = marauderLoadingReadyTag
	state.readyLabel = status
	state.readyStroke = uiStroke
	local avatar = self.avatars[state.seatIndex]
	applyReadyTag(state, avatar and avatar.ready == true) -- inferred equivalent call
end

function class:_prepareSeatedAvatar(model, seatIndex, generation)
	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if not humanoidRootPart or not humanoidRootPart:IsA("BasePart") then
		model:Destroy()
		return nil
	end
	model.PrimaryPart = humanoidRootPart
	for _, descendant in ipairs(model:GetDescendants()) do
		if
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Tool")
			or descendant:IsA("Sound")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Trail")
			or descendant:IsA("Beam")
			or descendant:IsA("Smoke")
			or descendant:IsA("Fire")
			or descendant:IsA("Sparkles")
		then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = descendant == humanoidRootPart
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.Massless = true
		end
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.AutoRotate = false
		humanoid.PlatformStand = true
		humanoid.Sit = true
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		pcall(function()
			humanoid.EvaluateStateMachine = false
		end)
	end

	model.Parent = self.avatarFolder
	model:PivotTo(self.seatFrames[seatIndex])
	local state = {
		model = model,
		animator = getAnimator(humanoid), -- inferred equivalent call
		rightHip = findMotor(model, "Right Hip"), -- inferred equivalent call
		leftHip = findMotor(model, "Left Hip"), -- inferred equivalent call
		rightShoulder = findMotor(model, "Right Shoulder"), -- inferred equivalent call
		leftShoulder = findMotor(model, "Left Shoulder"), -- inferred equivalent call
		rootJoint = findMotor(model, "RootJoint"), -- inferred equivalent call
		neck = findMotor(model, "Neck"), -- inferred equivalent call
		seatIndex = seatIndex,
		generation = generation,
	}
	self:_createReadyTag(state)
	state.animated = self:_playSeatedIdle(state, seatIndex)

	if
		not state.animated
		and not self.destroyed
		and self.avatarGenerations[seatIndex] == generation
		and model.Parent
	then
		applyFallbackSeatedPose(state)
	end
	return state
end

function class:_setAvatarReady(index, ready)
	local avatar = self.avatars[index]
	if not avatar or not avatar.model then
		if avatar then
			avatar.ready = ready
		end
		local pendingAvatarEntry = self.pendingAvatarEntries[index]
		if pendingAvatarEntry then
			pendingAvatarEntry.ready = ready
		end
		return
	end
	avatar.ready = ready
	applyReadyTag(avatar, ready) -- inferred equivalent call
end

function class:_spawnAvatar(userId, name, seatIndex, p)
	if self.destroyed then
		return
	end
	local userId2 = tonumber(userId) or 0
	if not self.seatFrames or not self.avatarFolder then
		self.pendingAvatarEntries[seatIndex] = {
			userId = userId2,
			name = name,
			ready = p == true,
		}
		return
	end
	self.pendingAvatarEntries[seatIndex] = nil
	local avatar = self.avatars[seatIndex]
	if avatar and avatar.userId == userId2 then
		self:_setAvatarReady(seatIndex, p == true)
		return
	end
	if avatar and avatar.model then
		stopIdleTrack(avatar) -- inferred equivalent call
		avatar.model:Destroy()
	end
	local avatarGeneration = (self.avatarGenerations[seatIndex] or 0) + 1
	self.avatarGenerations[seatIndex] = avatarGeneration
	self.avatars[seatIndex] = {
		loading = true,
		ready = p == true,
		userId = userId2,
	}
	task.spawn(function()
		local clone = AvatarProvider.GetR6Clone(userId2) or AvatarProvider.GetFallbackR6Clone()

		if not clone and self.placeholderFallback then
			clone = self.placeholderFallback:Clone()
		end
		if self.destroyed or self.avatarGenerations[seatIndex] ~= avatarGeneration then
			if clone then
				clone:Destroy()
			end
			return
		end
		if not clone then
			if self.avatarGenerations[seatIndex] == avatarGeneration then
				self.avatars[seatIndex] = nil
			end
			return
		end
		clone.Name = (name or "Passenger") .. "Avatar"
		local avatar = self:_prepareSeatedAvatar(clone, seatIndex, avatarGeneration)
		if not avatar then
			if self.avatarGenerations[seatIndex] == avatarGeneration then
				self.avatars[seatIndex] = nil
			end
			return
		end
		if self.destroyed or self.avatarGenerations[seatIndex] ~= avatarGeneration then
			stopIdleTrack(avatar) -- inferred equivalent call
			avatar.model:Destroy()
			return
		end
		local avatar2 = self.avatars[seatIndex]
		local ready = avatar2 and avatar2.ready or p == true
		avatar.userId = userId2
		self.avatars[seatIndex] = avatar
		self:_setAvatarReady(seatIndex, ready)
	end)
end

function class:_updateParallaxInput(input)
	if self.mode ~= "Lobby" then
		return
	end
	if input.UserInputType.Name:find("Gamepad") and input.KeyCode == Enum.KeyCode.Thumbstick2 then
		self.gamepadParallax = Vector2.new(input.Position.X, -input.Position.Y)
	elseif input.UserInputType == Enum.UserInputType.Touch and self.activeTouch == input then
		local currentCamera = Workspace.CurrentCamera
		local vector = currentCamera and currentCamera.ViewportSize or Vector2.new(1280, 720)
		local vector_2 = input.Position - self.touchStart
		self.touchParallax = Vector2.new(
			vector_2.X / math.max(vector.X * 0.3, 1),
			vector_2.Y / math.max(vector.Y * 0.3, 1)
		)
	end
end

function class:_acceptsContinueInput(input, flag): boolean
	if not self.awaitingContinue or os.clock() < (self.continueArmedAt or math.huge) then
		return false
	end

	local userInputType = input.UserInputType

	if
		userInputType == Enum.UserInputType.Touch
		or userInputType == Enum.UserInputType.MouseButton1
		or userInputType == Enum.UserInputType.MouseButton2
		or userInputType == Enum.UserInputType.MouseButton3
	then
		return true
	end
	if flag then
		return false
	end
	if userInputType == Enum.UserInputType.Keyboard then
		return input.KeyCode ~= Enum.KeyCode.Unknown
	end
	if string.find(userInputType.Name, "Gamepad", 1, true) == 1 then
		return input.KeyCode ~= Enum.KeyCode.Unknown
			and input.KeyCode ~= Enum.KeyCode.Thumbstick1
			and input.KeyCode ~= Enum.KeyCode.Thumbstick2
	end
	return false
end

function class:_bindInput()
	self:_connect(UserInputService.InputBegan, function(activeTouch, p)
		if self:_acceptsContinueInput(activeTouch, p) then
			self:RequestLobbyContinue()
			return
		end
		if p then
			return
		end
		if activeTouch.UserInputType == Enum.UserInputType.Touch and not self.activeTouch then
			self.activeTouch = activeTouch
			self.touchStart = activeTouch.Position
			self.touchParallax = Vector2.zero
		end
	end)
	self:_connect(UserInputService.InputChanged, function(input)
		self:_updateParallaxInput(input)
	end)
	self:_connect(UserInputService.InputEnded, function(activeTouch)
		if activeTouch == self.activeTouch then
			self.activeTouch = nil
			self.touchParallax = Vector2.zero
		elseif activeTouch.KeyCode == Enum.KeyCode.Thumbstick2 then
			self.gamepadParallax = Vector2.zero
		end
	end)
end

function class:_getParallaxTarget(): Vector2
	if self.mode ~= "Lobby" then
		return Vector2.zero
	end
	if self.activeTouch then
		return Vector2.new(math.clamp(self.touchParallax.X, -1, 1), math.clamp(self.touchParallax.Y, -1, 1))
	end
	if self.gamepadParallax.Magnitude > 0.05 then
		return Vector2.new(math.clamp(self.gamepadParallax.X, -1, 1), math.clamp(self.gamepadParallax.Y, -1, 1))
	end
	if UserInputService.MouseEnabled then
		local currentCamera = Workspace.CurrentCamera
		local vector = (currentCamera and currentCamera.ViewportSize or Vector2.new(1280, 720)) * 0.5
		local mouseLocation = UserInputService:GetMouseLocation()
		return Vector2.new(
			math.clamp((mouseLocation.X - vector.X) / math.max(vector.X, 1), -1, 1),
			math.clamp((mouseLocation.Y - vector.Y) / math.max(vector.Y, 1), -1, 1)
		)
	end
	return Vector2.zero
end

function class:_render(p)
	if self.destroyed then
		return
	end
	local now = os.clock()
	local elapsed = now - self.startedAt
	local cameraMove = self.cameraMove
	if cameraMove then
		local clamp01_2 = clamp01((now - cameraMove.startedAt) / math.max(cameraMove.duration, 0.001)) -- inferred equivalent call
		local value = TweenService:GetValue(
			clamp01_2,
			Config.ExtractionCameraMoveEasing,
			Config.ExtractionCameraMoveDirection
		)
		self.baseCameraCFrame = cameraMove.fromCFrame:Lerp(cameraMove.toCFrame, value)
		self.fieldOfView = cameraMove.fromFieldOfView + (cameraMove.toFieldOfView - cameraMove.fromFieldOfView) * value
		if clamp01_2 >= 1 then
			self.cameraMove = nil
		end
	end
	local countUpState = self.countUpState
	if countUpState then
		local clamp01_2 = clamp01((now - countUpState.startedAt) / math.max(countUpState.duration, 0.001)) -- inferred equivalent call
		local value = TweenService:GetValue(
			clamp01_2,
			Config.ExtractionValueCountUpEasing,
			Config.ExtractionValueCountUpDirection
		)
		local v = if clamp01_2 >= 1 then countUpState.target else math.floor(countUpState.target * value)
		self.commendationValue:set(formatCommendationValue(countUpState.id, v)) -- inferred equivalent call
	end
	if self.mode == "Lobby" and not self.lobbyReady then
		local product = Config.LobbyProgressCap * (1 - math.exp(-elapsed / Config.LobbyProgressTimeConstant))
		self.progressValue:set(product)
	end

	local parallaxTarget = self:_getParallaxTarget()
	local product = (parallaxTarget - self.parallax) * Config.ParallaxSpring
	self.parallaxVelocity += product * p
	self.parallaxVelocity *= math.exp(-Config.ParallaxDamping * p)
	self.parallax += self.parallaxVelocity * p

	local currentCamera = Workspace.CurrentCamera
	if currentCamera and self.baseCameraCFrame then
		local vector3 = Vector3.new(
			math.sin(now * 0.47) * Config.CameraBobPosition.X,
			math.sin(now * 0.82) * Config.CameraBobPosition.Y,
			math.sin(now * 0.36 + 1.2) * Config.CameraBobPosition.Z
		)

		local vector3_2 = Vector3.new(
			math.sin(now * 0.61) * Config.CameraBobRotation.X,
			math.sin(now * 0.43 + 0.8) * Config.CameraBobRotation.Y,
			math.sin(now * 0.73 + 1.7) * Config.CameraBobRotation.Z
		)

		local cframe = CFrame.Angles(-self.parallax.Y * Config.ParallaxPitch, -self.parallax.X * Config.ParallaxYaw, 0)
		local cframe2 = CFrame.new(vector3) * CFrame.Angles(vector3_2.X, vector3_2.Y, vector3_2.Z)
		local v = self.cameraShaker and self.cameraShaker:Update(p) or CFrame.new()
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CameraSubject = nil
		currentCamera.FieldOfView = self.fieldOfView
		currentCamera.CFrame = self.baseCameraCFrame * cframe * cframe2 * v
	end

	for i, avatar in pairs(self.avatars) do
		if avatar.animated ~= true and avatar.model and avatar.model.Parent then
			local angle = now * 1.15 + i * 0.73
			if avatar.rootJoint then
				avatar.rootJoint.Transform = CFrame.new(0, math.sin(angle) * 0.012, 0)
					* CFrame.Angles(math.sin(angle * 0.7) * 0.006108652381980153, 0, 0)
			end
			if avatar.neck then
				avatar.neck.Transform = CFrame.Angles(
					math.sin(angle * 0.55) * 0.007853981633974483,
					math.sin(angle * 0.37) * 0.005235987755982988,
					0
				)
			end
		end
	end

	UserInputService.MouseIconEnabled = false
end

function class:_startTipRotation()
	local clone = table.clone(Config.Tips)
	local random = Random.new(math.floor(os.clock() * 1000) % 2147483647)
	for i = #clone, 2, -1 do
		local integer = random:NextInteger(1, i)
		clone[i], clone[integer] = clone[integer], clone[i]
	end
	self.shuffledTips = clone
	self.tipIndex = 1
	self.statusText:set(clone[1])
	task.spawn(function()
		while not self.destroyed do
			task.wait(Config.TipInterval)
			if self.destroyed then
				break
			end
			self.tipIndex = self.tipIndex % #clone + 1
			if not self.lobbyStatusOverride then
				self.statusText:set(clone[self.tipIndex])
			end
		end
	end)
end

function class:SetLobbyStatus(lobbyStatusOverride)
	if self.mode ~= "Lobby" or self.destroyed then
		return
	end
	self.lobbyStatusOverride = lobbyStatusOverride
	if lobbyStatusOverride and lobbyStatusOverride ~= "" then
		self.statusText:set(lobbyStatusOverride)
	else
		self.lobbyStatusOverride = nil
		local shuffledTips = self.shuffledTips or Config.Tips
		self.statusText:set(shuffledTips[((self.tipIndex or 1) - 1) % #shuffledTips + 1])
	end
end

function class:_trackStoryPlayer(instance, props)
	if self.storyFolders[instance] or self.destroyed then
		return
	end
	local rosterIndex = math.max(1, math.floor(tonumber(instance:GetAttribute("RosterIndex")) or props))

	local indexSet = {}
	for k, storyFolder in self.storyFolders do
		if k.Parent then
			indexSet[storyFolder.index] = true
		end
	end
	if indexSet[rosterIndex] then
		rosterIndex = 1
		while indexSet[rosterIndex] do
			rosterIndex += 1
		end
	end
	local flag = rosterIndex <= #Config.PassengerSlots
	local storyFolder = {
		index = rosterIndex,
		userId = 0,
		identityGeneration = 0,
		ready = false,
	}
	self.storyFolders[instance] = storyFolder

	local currentBoolValue
	local function updateReady()
		if self.storyFolders[instance] ~= storyFolder then
			return
		end
		local value = currentBoolValue and currentBoolValue.Value == true or false
		if value and not storyFolder.ready then
			self:_playStorySound("playerReady")
		end
		storyFolder.ready = value
		if flag then
			self:_setAvatarReady(rosterIndex, value)
		end
		self:_updateStoryStatus()
	end
	local connection
	local function bindReady(boolValue): boolean
		if
			self.destroyed
			or self.storyFolders[instance] ~= storyFolder
			or not boolValue
			or not boolValue:IsA("BoolValue")
		then
			return false
		end
		if connection then
			connection:Disconnect()
			connection = nil
		end
		currentBoolValue = boolValue
		self:_connect(currentBoolValue.Changed, updateReady)
		updateReady()
		return true
	end
	if not bindReady(instance:FindFirstChild("Ready")) then
		connection = self:_connect(instance.ChildAdded, function(boolValue)
			if boolValue.Name == "Ready" then
				bindReady(boolValue)
			end
		end)
	end
	updateReady()
	if not flag then
		return
	end

	local function loadIdentity()
		storyFolder.identityGeneration += 1
		local identityGeneration = storyFolder.identityGeneration
		local userId = tonumber(instance:GetAttribute("UserId")) or 0
		if userId <= 0 then
			local success, userId2 = pcall(Players.GetUserIdFromNameAsync, Players, instance.Name)
			if success then
				userId = userId2
			end
		end
		if
			self.destroyed
			or self.storyFolders[instance] ~= storyFolder
			or storyFolder.identityGeneration ~= identityGeneration
		then
			return
		end
		storyFolder.userId = userId
		self:_spawnAvatar(userId, instance.Name, rosterIndex, currentBoolValue and currentBoolValue.Value == true)
	end
	task.spawn(loadIdentity)
	self:_connect(instance:GetAttributeChangedSignal("UserId"), function()
		task.spawn(loadIdentity)
	end)
end

function class:_updateStoryStatus()
	if self.mode ~= "Story" or self.destroyed or not self.loadingStatus then
		return
	end
	local expectedPlayers = tonumber(self.loadingStatus:GetAttribute("ExpectedPlayers")) or 0
	local count = 0
	local count2 = 0
	for instance in pairs(self.storyFolders) do
		if instance.Parent then
			count2 += 1
			local ready = instance:FindFirstChild("Ready")
			if ready and ready.Value then
				count += 1
			end
		end
	end
	expectedPlayers = math.max(expectedPlayers, count2, 1)
	local stage = self.loadingStatus:GetAttribute("Stage")
	if stage == "Started" then
		self:Destroy("StoryComplete")
		return
	end
	local countdown = tonumber(self.loadingStatus:GetAttribute("Countdown")) or -1
	local storyAllReady = (stage == "Waiting" or stage == "Countdown")
		and expectedPlayers <= count
		and expectedPlayers <= count2
	if storyAllReady and not self.storyAllReady then
		self:_playStorySound("allReady")
	end
	self.storyAllReady = storyAllReady
	if stage == "Countdown" and countdown >= 0 then
		self.statusText:set(Config.StoryCountdownLabel)
		self.countText:set(tostring(math.max(0, math.floor(countdown))))
		self.progressValue:set(1)
		if countdown ~= self.lastCountdown then
			self.lastCountdown = countdown
			if countdown <= 3 and countdown >= 1 and self.countdownBeep then
				self.countdownBeep:Play()
			elseif countdown <= 0 and self.countdownFinalBeep then
				self.countdownFinalBeep:Play()
			end
		end
		if countdown <= Config.StoryUIFadeLeadCount then
			self:_startStoryDepartureFade()
		end
	elseif expectedPlayers > count then
		self.statusText:set(Config.StoryLoadingLabel)
		self.countText:set(string.format("%d / %d", count, expectedPlayers))
		self.progressValue:set(math.min(count / expectedPlayers, Config.StoryReadyProgress))
	else
		self.statusText:set(Config.StoryReadyLabel)
		self.countText:set(string.format("%d / %d", count, expectedPlayers))
		self.progressValue:set(Config.StoryReadyProgress)
	end
end

function class:_waitExtraction(p): boolean
	local endTime = os.clock() + math.max(tonumber(p) or 0, 0)
	while not self.destroyed and os.clock() < endTime do
		RunService.Heartbeat:Wait()
	end
	return not self.destroyed
end

function class:_playExtractionTween(instance, tweenInfo, goal)
	if self.destroyed or not instance or not instance.Parent then
		return false
	end
	local tween = TweenService:Create(instance, tweenInfo, goal)
	self.activeExtractionTweens = self.activeExtractionTweens or {}
	table.insert(self.activeExtractionTweens, tween)
	tween:Play()
	local result = self:_waitExtraction(tweenInfo.Time)
	if not result then
		tween:Cancel()
	end
	tween:Destroy()
	local index = table.find(self.activeExtractionTweens, tween)
	if index then
		table.remove(self.activeExtractionTweens, index)
	end
	return result
end

function class:_playExtractionTweens(list, tweenInfo)
	if self.destroyed then
		return false
	end
	local tweens = {}
	self.activeExtractionTweens = self.activeExtractionTweens or {}
	for _, item in ipairs(list) do
		local instance = item.instance
		if not instance or not instance.Parent then
			for _, tween in ipairs(tweens) do
				tween:Destroy()
				local index = table.find(self.activeExtractionTweens, tween)
				if index then
					table.remove(self.activeExtractionTweens, index)
				end
			end
			return false
		end
		local tween = TweenService:Create(instance, tweenInfo, item.properties)
		table.insert(tweens, tween)
		table.insert(self.activeExtractionTweens, tween)
	end
	for _, tween in ipairs(tweens) do
		tween:Play()
	end
	local result = self:_waitExtraction(tweenInfo.Time)
	for _, tween in ipairs(tweens) do
		if not result then
			tween:Cancel()
		end
		tween:Destroy()
		local index = table.find(self.activeExtractionTweens, tween)
		if index then
			table.remove(self.activeExtractionTweens, index)
		end
	end
	return result
end

function class:_flashCommendationValue()
	local commendationValueLabel = self.commendationValueLabel
	local commendationValueScale = self.commendationValueScale
	if
		not (
			commendationValueLabel
			and commendationValueLabel.Parent
			and commendationValueScale
			and commendationValueScale.Parent
		)
	then
		return not self.destroyed
	end
	commendationValueLabel.TextColor3 = Theme.Menu.AccentCyan
	commendationValueScale.Scale = 1
	local result = self:_playExtractionTweens({
		{
			instance = commendationValueScale,
			properties = { Scale = Config.ExtractionValueFlashScale },
		},
		{
			instance = commendationValueLabel,
			properties = { TextColor3 = Config.ExtractionValueFlashColor },
		},
	}, TweenInfo.new(Config.ExtractionValueFlashInTime, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	if result then
		result = self:_waitExtraction(Config.ExtractionValueFlashHoldTime)
	end
	if result then
		result = self:_playExtractionTweens({
			{
				instance = commendationValueScale,
				properties = { Scale = 1 },
			},
			{
				instance = commendationValueLabel,
				properties = { TextColor3 = Theme.Menu.AccentCyan },
			},
		}, TweenInfo.new(Config.ExtractionValueFlashOutTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
	end
	commendationValueScale.Scale = 1
	commendationValueLabel.TextColor3 = Theme.Menu.AccentCyan
	return result
end

function class:_focusSeat(seatIndex, p)
	local spotlightCFrame = self:_getSpotlightCFrame(seatIndex)
	if not spotlightCFrame then
		return false
	end
	local duration = math.max(tonumber(p) or Config.ExtractionCameraMoveTime, 0)
	self.cameraMove = {
		startedAt = os.clock(),
		duration = duration,
		fromCFrame = self.baseCameraCFrame,
		toCFrame = spotlightCFrame,
		fromFieldOfView = self.fieldOfView,
		toFieldOfView = Config.ExtractionSpotlightFieldOfView,
	}
	self:_playExtractionSound("hydraulic")
	return self:_waitExtraction(duration)
end

function class:_playCommendation(entry, p)
	local commendationCard = self.commendationCard
	local commendationNameLabel = self.commendationNameLabel
	local commendationTitleLabel = self.commendationTitleLabel
	local commendationDescriptorLabel = self.commendationDescriptorLabel
	local commendationValueLabel = self.commendationValueLabel
	if
		not (
			commendationCard
			and commendationNameLabel
			and commendationTitleLabel
			and commendationDescriptorLabel
			and commendationValueLabel
		)
	then
		return false
	end

	local startTime = os.clock()
	self.commendationName:set(resolveCommendationName(entry))
	self.commendationTitle:set(entry.title)
	self.commendationDescriptor:set(entry.descriptor)
	self.commendationValue:set(entry.valueIsNumeric and formatCommendationValue(entry.id, 0) or tostring(entry.value)) -- inferred equivalent call
	commendationCard.GroupTransparency = 0
	commendationNameLabel.TextTransparency = 1
	commendationNameLabel.Position = UDim2.new(0, 0, 0, 8)
	commendationTitleLabel.TextTransparency = 1
	commendationTitleLabel.Position = UDim2.new(0, 0, 0, 38)
	commendationDescriptorLabel.TextTransparency = 1
	commendationValueLabel.TextTransparency = 1
	commendationValueLabel.TextColor3 = Theme.Menu.AccentCyan
	if self.commendationValueScale then
		self.commendationValueScale.Scale = 1
	end
	self:_playExtractionSound("hit")

	if not self:_playExtractionTween(
		commendationNameLabel,
		TweenInfo.new(Config.ExtractionNameFadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ TextTransparency = 0, Position = UDim2.new(0, 0, 0, 0) }
	) then
		return false
	end

	self:_playExtractionSound("whoosh")

	if not self:_playExtractionTween(
		commendationTitleLabel,
		TweenInfo.new(Config.ExtractionTitleFadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ TextTransparency = 0, Position = UDim2.new(0, 0, 0, 30) }
	) then
		return false
	end

	if not self:_waitExtraction(Config.ExtractionDescriptorDelay) then
		return false
	end

	if not self:_playExtractionTween(
		commendationDescriptorLabel,
		TweenInfo.new(Config.ExtractionDescriptorFadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ TextTransparency = 0.04 }
	) then
		return false
	end

	local tween = TweenService:Create(
		commendationValueLabel,
		TweenInfo.new(Config.ExtractionDescriptorFadeTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ TextTransparency = 0 }
	)
	table.insert(self.activeExtractionTweens, tween)
	tween:Play()
	if entry.valueIsNumeric then
		local duration = math.max(
			tonumber(entry.countUpDuration) or Config.ExtractionValueCountUpTime,
			Config.ExtractionValueMinimumCountUpTime
		)

		self.countUpState = {
			id = entry.id,
			target = math.max(tonumber(entry.value) or 0, 0),
			startedAt = os.clock(),
			duration = duration,
		}
		self:_playExtractionSound("count")
		if not self:_waitExtraction(duration) then
			self.countUpState = nil
			self:_stopExtractionSound("count")
			tween:Cancel()
			tween:Destroy()
			return false
		end
		self.commendationValue:set(formatCommendationValue(entry.id, entry.value)) -- inferred equivalent call
		self.countUpState = nil
		self:_stopExtractionSound("count")
		self:_playExtractionSound("finish")
		if not self:_flashCommendationValue() then
			tween:Cancel()
			tween:Destroy()
			return false
		end
	elseif not self:_waitExtraction(Config.ExtractionDescriptorFadeTime) then
		tween:Cancel()
		tween:Destroy()
		return false
	end

	tween:Destroy()
	local index = table.find(self.activeExtractionTweens, tween)
	if index then
		table.remove(self.activeExtractionTweens, index)
	end

	local clamped = math.max(
		(tonumber(p) or Config.ExtractionSecondsPerPlayer) - (os.clock() - startTime) - Config.ExtractionCardExitTime,
		0
	)

	if not self:_waitExtraction(clamped) then
		return false
	end
	return self:_playExtractionTween(
		commendationCard,
		TweenInfo.new(Config.ExtractionCardExitTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ GroupTransparency = 1 }
	)
end

function class:_playExtractionBanner()
	local extractionBanner = self.extractionBanner
	if not extractionBanner then
		return self:_waitExtraction(
			Config.ExtractionBannerDelay + Config.ExtractionBannerFadeInTime + Config.ExtractionBannerHold
				+ Config.ExtractionBannerExitTime
		)
	end
	if not self:_waitExtraction(Config.ExtractionBannerDelay) then
		return false
	end
	local list = { { instance = extractionBanner, properties = { GroupTransparency = 0 } } }
	if self.extractionBannerScale then
		self.extractionBannerScale.Scale = Config.ExtractionBannerStartScale
		table.insert(list, { instance = self.extractionBannerScale, properties = { Scale = 1 } })
	end
	if not self:_playExtractionTweens(
		list,
		TweenInfo.new(Config.ExtractionBannerFadeInTime, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	) then
		return false
	end

	if not self:_waitExtraction(Config.ExtractionBannerHold) then
		return false
	end
	return self:_playExtractionTween(
		extractionBanner,
		TweenInfo.new(Config.ExtractionBannerExitTime, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ GroupTransparency = 1 }
	)
end

function class:_runExtraction(loadingStatus)
	if self.mode ~= "Extraction" or self.destroyed then
		return
	end
	if not self.baseCameraCFrame or not self.extractionWideCameraCFrame then
		self:Destroy("ExtractionSceneUnavailable")
		return
	end

	self:_playExtractionSound("impact")
	if self.extractionCover then
		self:_playExtractionTween(
			self.extractionCover,
			TweenInfo.new(Config.ExtractionRevealFadeTime, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ BackgroundTransparency = 1 }
		)
	end

	if not self:_playExtractionBanner() then
		return
	end

	local secondsPerPlayer = math.max(tonumber(loadingStatus.secondsPerPlayer) or Config.ExtractionSecondsPerPlayer, 1)
	for _, entry in ipairs(loadingStatus.entries or {}) do
		if self.destroyed then
			break
		end
		local presentationSeconds = math.max(tonumber(entry.presentationSeconds) or secondsPerPlayer, 1)
		local min = math.min(Config.ExtractionCameraMoveTime, presentationSeconds)
		if
			not self:_focusSeat(entry.seatIndex, min)
			or not self:_playCommendation(entry, math.max(presentationSeconds - min, 0))
		then
			break
		end
	end

	self.countUpState = nil
	self:_stopExtractionSound("count")
	if self.commendationCard then
		self.commendationCard.GroupTransparency = 1
	end
	self.cameraMove = {
		startedAt = os.clock(),
		duration = Config.ExtractionCameraMoveTime,
		fromCFrame = self.baseCameraCFrame,
		toCFrame = self.extractionWideCameraCFrame,
		fromFieldOfView = self.fieldOfView,
		toFieldOfView = Config.ExtractionWideFieldOfView,
	}
	self:_waitExtraction(Config.ExtractionCameraMoveTime)
	self:_waitExtraction(Config.ExtractionOutroHold)

	self:_startStoryDepartureFade()
	if self.extractionCover and self.extractionCover.Parent then
		self:_playExtractionTween(
			self.extractionCover,
			TweenInfo.new(Config.ExtractionDepartureFadeTime, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
			{ BackgroundTransparency = 0 }
		)
	end

	if self.destroyed then
		return
	end

	self.extractionAwaitingServerStop = true
	task.delay(math.max(tonumber(Config.ExtractionServerStopWatchdog) or 0, 0), function()
		if self.destroyed or not self.extractionAwaitingServerStop then
			return
		end
		warn("[MarauderLoading] Extraction server stop watchdog elapsed; restoring the presentation state")
		self:Destroy("ExtractionStopWatchdog")
	end)
end

function class:_watchStory(loadingStatus)
	self.loadingStatus = loadingStatus
	task.spawn(function()
		local values = Workspace:WaitForChild("Values", 30)
		local loadingFinished = values and values:WaitForChild("LoadingFinished", 30)
		if not loadingFinished or self.destroyed then
			return
		end
		if loadingFinished.Value then
			self:Destroy("StoryComplete")
		else
			self:_connect(loadingFinished:GetPropertyChangedSignal("Value"), function()
				if loadingFinished.Value then
					self:Destroy("StoryComplete")
				end
			end)
		end
	end)
	self.countdownBeep = Instance.new("Sound")
	self.countdownBeep.Name = "MarauderCountdownBeep"
	self.countdownBeep.SoundId = SoundCues.Countdown
	self.countdownBeep.Volume = 0.65
	self.countdownBeep.SoundGroup = getEffectsSoundGroup()
	self.countdownBeep.Parent = SoundService
	self.countdownFinalBeep = Instance.new("Sound")
	self.countdownFinalBeep.Name = "MarauderCountdownFinalBeep"
	self.countdownFinalBeep.SoundId = SoundCues.CountdownFinal
	self.countdownFinalBeep.PlaybackSpeed = 1.5
	self.countdownFinalBeep.Volume = 0.7
	self.countdownFinalBeep.SoundGroup = getEffectsSoundGroup()
	self.countdownFinalBeep.Parent = SoundService

	local contentIds = { self.countdownBeep, self.countdownFinalBeep }
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(contentIds)
		end)
	end)

	local players = loadingStatus:WaitForChild("Players", 10)
	if not players then
		warn("[MarauderLoading] LoadingStatus.Players is missing")
		return
	end
	local children = players:GetChildren()
	table.sort(children, function(a, b): boolean
		local rosterIndex = tonumber(a:GetAttribute("RosterIndex")) or math.huge
		local rosterIndex2 = tonumber(b:GetAttribute("RosterIndex")) or math.huge
		if rosterIndex == rosterIndex2 then
			return a.Name < b.Name
		end
		return rosterIndex < rosterIndex2
	end)
	for i, child in ipairs(children) do
		self:_trackStoryPlayer(child, i)
	end
	self:_connect(players.ChildAdded, function(instance)
		self:_trackStoryPlayer(instance, #players:GetChildren())
		self:_updateStoryStatus()
	end)
	self:_connect(players.ChildRemoved, function(key)
		self.storyFolders[key] = nil
		self:_updateStoryStatus()
	end)
	for _, attributeName in ipairs({ "ExpectedPlayers", "Stage", "Countdown" }) do
		self:_connect(loadingStatus:GetAttributeChangedSignal(attributeName), function()
			self:_updateStoryStatus()
		end)
	end
	self:_updateStoryStatus()
end

function class:_startRenderLoop()
	self.renderStepName = "MarauderLoading_" .. self.mode
	RunService:BindToRenderStep(self.renderStepName, Enum.RenderPriority.Camera.Value + 10, function(dt)
		self:_render(dt)
	end)
end

function class:_markPresented()
	if self.destroyed then
		return
	end
	dict2[self.mode] = true
	self.presented = true
end

function class:_crossfadeToMenu(sound)
	local music = self.music
	if sound and sound:IsA("Sound") then
		if music and sound.SoundId == music.SoundId and music.TimePosition > 0 then
			pcall(function()
				sound.TimePosition = music.TimePosition
			end)
		end
		if not sound.IsPlaying then
			sound:Play()
		end
		TweenService:Create(sound, TweenInfo.new(1.2, Enum.EasingStyle.Linear), {
			Volume = Config.MenuAmbienceVolume,
		}):Play()
	end
	if music then
		TweenService:Create(music, TweenInfo.new(1.2, Enum.EasingStyle.Linear), { Volume = 0 }):Play()
	end
	return music
end

function class:RequestLobbyContinue()
	self.continueRequested = true
	self.awaitingContinue = false
end

function class:MarkLobbyReady(sound, flag, callback)
	if self.mode ~= "Lobby" or self.destroyed or self.lobbyReady then
		return
	end
	self.lobbyReady = true
	task.spawn(function()
		local duration = Config.MinimumLobbyDuration - (os.clock() - self.startedAt)
		if duration > 0 then
			task.wait(duration)
		end
		if self.destroyed then
			return
		end
		self.progressValue:set(1)
		task.wait(0.42)
		if self.destroyed then
			return
		end
		local lobbyArrivalStart = LocalPlayer:GetAttribute("LobbyArrivalStart") or self.startedAt
		local startTime = os.clock()
		LocalPlayer:SetAttribute("LobbyPromptMs", math.round((startTime - lobbyArrivalStart) * 1000))
		if not flag and not self.continueRequested then
			self.awaitingContinue = true
			self.continueArmedAt = os.clock() + Config.ContinueInputDelay
			local lobbyStatus
			if UserInputService.TouchEnabled then
				lobbyStatus = Config.ContinuePromptMobile
			else
				lobbyStatus = Config.ContinuePrompt
			end
			self:SetLobbyStatus(lobbyStatus)
			repeat
				task.wait()
			until self.continueRequested or self.destroyed
			if self.destroyed then
				return
			end
			self.awaitingContinue = false
		end
		local elapsed = os.clock() - startTime

		local marauderLoadingTransition = Instance.new("ScreenGui")
		marauderLoadingTransition.Name = "MarauderLoadingTransition"
		marauderLoadingTransition.DisplayOrder = 10002
		marauderLoadingTransition.IgnoreGuiInset = true
		marauderLoadingTransition.ScreenInsets = Enum.ScreenInsets.None
		marauderLoadingTransition.ResetOnSpawn = false
		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundColor3 = Color3.new(0, 0, 0)
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Parent = marauderLoadingTransition
		marauderLoadingTransition.Parent = LocalPlayer:WaitForChild("PlayerGui")

		local tween = TweenService:Create(frame, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0,
		})
		tween:Play()
		tween.Completed:Wait()
		self:Destroy("LobbyComplete", true)
		local music = self:_crossfadeToMenu(sound)
		if callback and callback() then
			dict3[self.mode] = true
			local endTime = os.clock() + 2
			while callback() and os.clock() < endTime do
				task.wait()
			end
		else
			local frameTween = TweenService:Create(
				frame,
				TweenInfo.new(0.38, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 1 }
			)
			frameTween:Play()
			frameTween.Completed:Wait()
		end
		marauderLoadingTransition:Destroy()
		LocalPlayer:SetAttribute("LobbyPlayableMs", math.round((os.clock() - lobbyArrivalStart - elapsed) * 1000))
		dict3[self.mode] = true
		if music then
			task.delay(0.5, function()
				music:Destroy()
			end)
		end
	end)
end

function class:Destroy(kind: string, flag)
	if self.destroyed then
		return
	end
	self.destroyed = true
	self.extractionAwaitingServerStop = false
	if kind ~= "LobbyComplete" then
		dict3[self.mode] = true
	end
	if self.renderStepName then
		RunService:UnbindFromRenderStep(self.renderStepName)
	end
	if self.cameraShake then
		pcall(function()
			self.cameraShake:StartFadeOut(Config.StoryCameraShake.FadeOut)
		end)
	end
	if self.cameraShaker then
		self.cameraShaker:Stop()
	end
	self.cameraShake = nil
	self.cameraShaker = nil
	for _, avatar in pairs(self.avatars) do
		stopIdleTrack(avatar) -- inferred equivalent call
	end

	for _, heliSound in ipairs(self.heliSounds or {}) do
		heliSound:Stop()
		heliSound:Destroy()
	end
	table.clear(self.heliSounds)
	table.clear(self.heliSoundVolumes)
	self.countUpState = nil
	self.cameraMove = nil
	for _, activeExtractionTween in ipairs(self.activeExtractionTweens or {}) do
		pcall(function()
			activeExtractionTween:Cancel()
			activeExtractionTween:Destroy()
		end)
	end
	table.clear(self.activeExtractionTweens)
	for _, extractionSound in pairs(self.extractionSounds or {}) do
		extractionSound:Stop()
		extractionSound:Destroy()
	end
	table.clear(self.extractionSounds)
	for _, storySound in pairs(self.storySounds or {}) do
		storySound:Stop()
		storySound:Destroy()
	end
	table.clear(self.storySounds)
	self:_dismissArrivalCover()
	for _, connection in ipairs(self.connections) do
		connection:Disconnect()
	end
	table.clear(self.connections)
	if self.scope then
		self.scope:doCleanup()
	end
	if self.scene then
		self.scene:Destroy()
	end
	if self.placeholderFallback then
		self.placeholderFallback:Destroy()
	end
	if self.countdownBeep then
		self.countdownBeep:Destroy()
	end
	if self.countdownFinalBeep then
		self.countdownFinalBeep:Destroy()
	end
	if self.music and not flag then
		self.music:Destroy()
	end
	self:_restorePresentationState(kind)
	if dict[self.mode] == self then
		dict[self.mode] = nil
		updatePresenting() -- inferred equivalent call
	end
end

local function newSession(mode, loadingStatus)
	local self = setmetatable({
		mode = mode,
		startedAt = os.clock(),
		connections = {},
		avatars = {},
		avatarGenerations = {},
		pendingAvatarEntries = {},
		extractionAvatarSeats = {},
		storyFolders = {},
		storySounds = {},
		storyAllReady = false,
		heliSounds = {},
		heliSoundVolumes = {},
		extractionSounds = {},
		activeExtractionTweens = {},
		suppressedScreenGuis = {},
		seatedIdleSeed = math.floor(os.clock() * 1_000_000) % 2147483647,
		parallax = Vector2.zero,
		parallaxVelocity = Vector2.zero,
		gamepadParallax = Vector2.zero,
		touchParallax = Vector2.zero,
	}, class)
	if mode == "Extraction" and type(loadingStatus) == "table" then
		if type(loadingStatus.bannerSubtitle) == "string" and loadingStatus.bannerSubtitle ~= "" then
			self.extractionBannerSubtitle = loadingStatus.bannerSubtitle
		end
		for _, entry in ipairs(loadingStatus.entries or {}) do
			local seatIndex = math.clamp(math.floor(tonumber(entry.seatIndex) or 1), 1, 6)
			self.extractionAvatarSeats[seatIndex] = true
			self.pendingAvatarEntries[seatIndex] = {
				userId = tonumber(entry.userId) or 0,
				name = entry.name,
				ready = true,
			}
		end
	end
	dict2[mode] = false
	dict3[mode] = false
	dict4[mode] = false
	dict[mode] = self
	updatePresenting() -- inferred equivalent call
	local success, result = xpcall(function()
		self:_capturePresentationState()
		self:_suppressLobbyScreenGuis()
		self:_createInterface()
		self:_createMusic()
		self:_createStorySounds()
		self:_createExtractionSounds()
		self:_startRenderLoop()
		if mode == "Lobby" then
			self:_bindInput()
			self:_startTipRotation()
		end
		self:_markPresented()
		if mode == "Story" then
			task.spawn(function()
				local success, result = xpcall(function()
					self:_watchStory(loadingStatus)
				end, debug.traceback)
				if not success and not self.destroyed then
					warn("[MarauderLoading] Story status binding failed:\n" .. tostring(result))
				end
			end)
		end
		task.spawn(function()
			local success, result = xpcall(function()
				self:_prepareScene()
				if mode == "Extraction" and not self.destroyed then
					self:_runExtraction(loadingStatus)
				end
			end, debug.traceback)
			if not success then
				warn("[MarauderLoading] 3D presentation failed; keeping the UI fallback:\n" .. tostring(result))
				dict4[mode] = true
				self:_dismissArrivalCover()
				if mode == "Extraction" then
					self:Destroy("ExtractionError")
				end
			end
		end)
	end, debug.traceback)
	if not success then
		self:Destroy("InitializationFailed")
		error(result, 0)
	end
	return self
end

function MarauderLoading.ShowArrivalCover(p)
	return showArrivalCover(p)
end

function MarauderLoading.DismissArrivalCover(p)
	dismissArrivalCover(p)
end

function MarauderLoading.StartLobby()
	return dict.Lobby or newSession("Lobby")
end

function MarauderLoading.StartStory(loadingStatus)
	return dict.Story or newSession("Story", loadingStatus)
end

function MarauderLoading.StartExtraction(loadingStatus)
	local story = dict.Story
	if story then
		story:Destroy("ExtractionStarted")
	end
	local extraction = dict.Extraction
	if extraction then
		extraction:Destroy("ExtractionRestarted")
	end
	return newSession("Extraction", loadingStatus)
end

function MarauderLoading.StopExtraction(value: string?)
	local extraction = dict.Extraction
	if extraction then
		extraction:Destroy(value or "ExtractionStopped")
	end
end

function MarauderLoading.GetActive(key)
	return dict[key]
end

function MarauderLoading.IsPresenting()
	return lastHasKey
end

function MarauderLoading.GetDismissState(key)
	return dict3[key]
end

function MarauderLoading.WaitUntilPresented(key, p): boolean
	local endTime = os.clock() + (tonumber(p) or 15)
	repeat
		if dict2[key] then
			return true
		end
		task.wait(0.05)
	until os.clock() >= endTime
	return dict2[key] == true
end

function MarauderLoading.WaitUntilSceneReady(key, p): boolean
	local endTime = os.clock() + (tonumber(p) or 15)
	repeat
		if dict4[key] then
			return true
		end
		task.wait(0.05)
	until os.clock() >= endTime
	return dict4[key] == true
end

function MarauderLoading.WaitUntilDismissed(key): boolean
	while dict3[key] == false do
		task.wait(0.05)
	end
	return true
end

return MarauderLoading