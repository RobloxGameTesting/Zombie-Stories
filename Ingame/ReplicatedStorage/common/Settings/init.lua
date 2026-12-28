if game:GetService("RunService"):IsServer() then
	return {}
end

local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local common = ReplicatedStorage.common

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scope = Fusion.scoped(Fusion)
local peek = Fusion.peek

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local SettingsGui = require(script.SettingsGui)
local settingsGui = SettingsGui(scope, GameState.Data.IsLobby)
local panel = settingsGui.Panel
local redEvents = game.ReplicatedStorage.common.RedEvents

local Icon = require("@game/ReplicatedStorage/common/Icon")
local ZSLib = require(script:WaitForChild("ZSLib"))
require(script:WaitForChild("BannerNotificationModule"))
local Signal = require("@game/ReplicatedStorage/common/Signal")

local DefaultSettings = require("@self/DefaultSettings")
local MainMenuThemes = require("@self/MainMenuThemes")

local SettingsEvent = require(redEvents.General.SettingsEvent)
local SettingsFunction = require(redEvents.General.SettingsFunction)
local container, tab, tab2, tab3, tab4, tab5

local Settings = {}
Settings.Scope = scope

local value
local fn
function Settings.UseLobbyStatsFooter()
	if not GameState.Data.IsLobby then
		return ""
	end
	if not value then
		value = scope:Value("")
		if fn then
			fn()
		end
	end
	return value
end
Settings.SettingsChanged = Signal.new()
Settings.OpenChanged = Signal.new()

local click = script:WaitForChild("click")
local visibilityController = require(script:WaitForChild("VisibilityController")).new(settingsGui, function(p)
	click:Play()
	Settings.OpenChanged:Fire(p)
end, function()
	if Settings.SettingsIcon and Settings.SettingsIcon.isSelected then
		Settings.SettingsIcon:deselect()
	end
end)
local setOpened = visibilityController.SetOpened
Settings.SetSuppressed = visibilityController.SetSuppressed
settingsGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local MarauderLoading = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading)
MarauderLoading.PresentingChanged:Connect(function(p)
	Settings.SetSuppressed("LoadingPresentation", p)
end)
Settings.SetSuppressed("LoadingPresentation", MarauderLoading.IsPresenting())

local success, result = SettingsFunction:Call({ Type = "GetSavedSettings" }):Await()
local v = if success and result then result else DefaultSettings

if not success then
	warn("[Settings] Could not fetch saved settings, using defaults")
end

if v.Sound.VoiceVolume == nil then
	v.Sound.VoiceVolume = DefaultSettings.Sound.VoiceVolume
end

for k, v2 in v do
	Settings[k] = {}
	for k2, value2 in v2 do
		if typeof(value2) == "table" then
			Settings[k][k2] = value2
		else
			local state = scope:Value(value2)
			Settings[k][k2] = state

			scope:Observer(state):onChange(function()
				local list = { k, k2 }
				Settings.SettingsChanged:Fire(list, peek(state))
			end)
		end
	end
end

local function applyVoiceVolume() -- 1 equivalent call inferred from this helper
	Players.LocalPlayer:SetAttribute("StoryVoiceVolume", peek(Settings.Sound.VoiceVolume))
end
applyVoiceVolume() -- inferred equivalent call
scope:Observer(Settings.Sound.VoiceVolume):onChange(applyVoiceVolume)

local function resolveQualityTier(kind: string, lastQualityTier) -- 2 equivalent calls inferred from this helper
	if kind ~= "Auto" then
		return kind
	end
	local UserInputService = game:GetService("UserInputService")
	local clientCPULoad = Players.LocalPlayer:GetAttribute("ClientCPULoad") or 0
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled or clientCPULoad >= 60 then
		return "Low"
	elseif lastQualityTier == "Low" and clientCPULoad > 50 then
		return "Low"
	elseif clientCPULoad >= 35 then
		return "Medium"
	elseif lastQualityTier == "Medium" and clientCPULoad > 28 then
		return "Medium"
	end
	return "High"
end

local fn2
if GameState.Data.IsLobby and Settings.Graphics and Settings.Graphics.QualityTier then
	fn2 = require(script.LobbyQualitySampler)(Players.LocalPlayer, function()
		return peek(Settings.Graphics.QualityTier)
	end, MarauderLoading)
	fn2()
	scope:Observer(Settings.Graphics.QualityTier):onChange(function()
		fn2()
	end)
elseif Settings.Graphics and Settings.Graphics.QualityTier then
	local lastQualityTier = resolveQualityTier("Auto") -- inferred equivalent call
	local lastQualityTier2
	local v2 = 0
	local currentQualityTier
	fn2 = function()
		local qualityTier = peek(Settings.Graphics.QualityTier)
		if qualityTier == "Auto" then
			if currentQualityTier ~= "Auto" then
				lastQualityTier = resolveQualityTier("Auto") -- inferred equivalent call
				lastQualityTier2 = nil
				v2 = 0
			else
				local qualityTier2 = resolveQualityTier("Auto", lastQualityTier)
				if qualityTier2 == lastQualityTier then
					lastQualityTier2 = nil
					v2 = 0
				else
					v2 = if qualityTier2 == lastQualityTier2 then v2 + 1 else 1
					lastQualityTier2 = qualityTier2
					if v2 >= 3 then
						lastQualityTier = qualityTier2
						lastQualityTier2 = nil
						v2 = 0
					end
				end
			end
		else
			lastQualityTier2 = nil
			v2 = 0
		end
		currentQualityTier = qualityTier
		Players.LocalPlayer:SetAttribute("QualityTier", qualityTier)
		Players.LocalPlayer:SetAttribute(
			"ResolvedQualityTier",
			if qualityTier == "Auto" then lastQualityTier else qualityTier
		)
	end
	fn2()
	scope:Observer(Settings.Graphics.QualityTier):onChange(fn2)
end

panel.Header.Exit.MouseButton1Click:Connect(function()
	setOpened(false)
end)

function Settings:Init()
	local result = ZSLib:Init(panel, Settings.SettingsChanged)

	container = result:Tab("GRAPHICS")

	container:Header("DISPLAY")

	container:Number(
		"FIELD OF VIEW",
		peek(Settings.Graphics.BaseFOV),
		function(p)
			Settings.Graphics.BaseFOV:set(p)
		end,
		40,
		110,
		1 / 70
	)

	local fn3 = container:Toggle(
		"BULLET TRACERS",
		peek(Settings.Graphics.BulletTracers),
		function(p)
			Settings.Graphics.BulletTracers:set(p)
		end,
		"Show bullet trails when shooting."
	)

	local fn4 = container:Toggle("BULLET SHELLS", peek(Settings.Graphics.BulletShells), function(p)
		Settings.Graphics.BulletShells:set(p)
	end, "Show bullet shell ejection effects.")

	local fn5 = container:Toggle(
		"ANIMATED TEXTURES",
		peek(Settings.Graphics.AnimatedTextures),
		function(p)
			Settings.Graphics.AnimatedTextures:set(p)
		end
	)

	local fn6 = container:Toggle("BULLET HOLES", peek(Settings.Graphics.BulletHoles), function(p)
		Settings.Graphics.BulletHoles:set(p)
	end, "Create bullet holes upon shooting.")

	container:Header("ZOMBIES")

	local dict = {
		[1] = { "VERY LOW", 4 },
		[2] = { "LOW", 3 },
		[3] = { "MEDIUM", 2 },
		[4] = { "HIGH", 1 },
	}

	local dropdown = container:Dropdown(
		"ZOMBIE QUALITY",
		dict,
		dict[peek(Settings.Graphics.ZombieQuality)][1],
		function(p, _)
			Settings.Graphics.ZombieQuality:set(p)
		end,
		"The detail level of zombie models."
	)

	local fn7 = container:Toggle("FLINCHING", peek(Settings.Graphics.Flinching), function(p)
		Settings.Graphics.Flinching:set(p)
	end, "Zombies will flinch when shot.")

	local fn8 = container:Toggle("RAGDOLLS", peek(Settings.Graphics.Ragdolls), function(p)
		Settings.Graphics.Ragdolls:set(p)
	end, "Zombies will ragdoll on death.")

	local number = container:Number(
		"RAGDOLL TIME",
		peek(Settings.Graphics.RagdollTimer),
		function(p)
			Settings.Graphics.RagdollTimer:set(p)
		end,
		0,
		4,
		0.0625
	)

	local fn9 = container:Toggle(
		"ARMOR DESTROY EFFECT",
		peek(Settings.Graphics.ArmorDestroyEffect),
		function(p)
			Settings.Graphics.ArmorDestroyEffect:set(p)
		end,
		"Animations for armor flying off when broken."
	)

	local fn10 = container:Toggle(
		"HEADGEAR EFFECT",
		peek(Settings.Graphics.HeadgearHeadshot),
		function(p)
			Settings.Graphics.HeadgearHeadshot:set(p)
		end,
		"Headgear flies off on headshot kill."
	)

	local dict2 = {
		[1] = { "DISABLED", 4 },
		[2] = { "LOW", 3 },
		[3] = { "MEDIUM", 2 },
		[4] = { "HIGH", 1 },
	}

	local containerDropdown = container:Dropdown(
		"PARTICLE QUALITY",
		dict2,
		dict2[peek(Settings.Graphics.ParticleQuality)][1],
		function(p, _)
			Settings.Graphics.ParticleQuality:set(p)
		end,
		"Set the quality of blood and impact effects."
	)

	container:Header("MISC")

	local fn11 = container:Toggle(
		"HIDE NEARBY PLAYERS",
		peek(Settings.Graphics.HideNearbyPlayers),
		function(p)
			Settings.Graphics.HideNearbyPlayers:set(p)
		end,
		"Nearby player characters will be made transparent."
	)

	local fn12 = container:Toggle(
		"PROCEDURAL ANIMATIONS",
		peek(Settings.Graphics.ProceduralAnimations),
		function(p)
			Settings.Graphics.ProceduralAnimations:set(p)
		end,
		"Use procedural IK leg animations instead of default walk."
	)

	local fn13 = container:Toggle(
		"SHOW MELEE HITBOXES",
		peek(Settings.Graphics.ShowMeleeHitboxes),
		function(p)
			Settings.Graphics.ShowMeleeHitboxes:set(p)
		end,
		"Show raycast hitboxes when swinging melee."
	)

	local fn14 = container:Toggle(
		"DISPLAY DAMAGE INDICATORS",
		peek(Settings.Graphics.DisplayDamageIndicators),
		function(p)
			Settings.Graphics.DisplayDamageIndicators:set(p)
		end,
		"Show damage dealt per hit on each shot."
	)

	local dropdown2
	if GameState.Data.IsLobby and workspace:GetAttribute("LobbyQualityTiers") == true then
		container:Header("PERFORMANCE")

		local v = {
			[1] = { "AUTO", 1 },
			[2] = { "HIGH", 2 },
			[3] = { "MEDIUM", 3 },
			[4] = { "LOW", 4 },
		}
		local lobbyQualityTiers = { "Auto", "High", "Medium", "Low" }
		local dict3 = { Auto = "AUTO", High = "HIGH", Medium = "MEDIUM", Low = "LOW" }

		local byQualityTier = {
			High = { zombie = 4, particle = 4, procedural = true, animated = true },
			Medium = { zombie = 3, particle = 3, procedural = true, animated = true },
			Low = { zombie = 1, particle = 1, procedural = false, animated = false },
		}

		local function applyQualityTier(lobbyQualityTier)
			local qualityTier
			if lobbyQualityTier == "Auto" then
				qualityTier = Players.LocalPlayer:GetAttribute("ResolvedQualityTier")
			else
				qualityTier = lobbyQualityTier
			end

			local entry = byQualityTier[qualityTier]
			if not entry then
				return
			end

			Settings.Graphics.ZombieQuality:set(entry.zombie)
			dropdown:set(dict[entry.zombie][1])
			Settings.Graphics.ParticleQuality:set(entry.particle)
			containerDropdown:set(dict2[entry.particle][1])
			Settings.Graphics.ProceduralAnimations:set(entry.procedural)
			fn12(entry.procedural)
			Settings.Graphics.AnimatedTextures:set(entry.animated)
			fn5(entry.animated)
			Settings.SettingsChanged:Fire()
		end

		function Settings.SetLobbyQualityTier(lobbyQualityTier)
			Settings.Graphics.QualityTier:set(lobbyQualityTier)
			fn2()
			applyQualityTier(lobbyQualityTier)
			if dropdown2 then
				dropdown2:set(dict3[lobbyQualityTier])
			end
		end
		dropdown2 = container:Dropdown(
			"QUALITY TIER",
			v,
			Settings.Graphics.QualityTier and dict3[peek(Settings.Graphics.QualityTier)] or "AUTO",
			function(key, _)
				local lobbyQualityTier = lobbyQualityTiers[key] or "Auto"
				Settings.SetLobbyQualityTier(lobbyQualityTier)
			end,
			"Quickly set overall graphics quality. Auto adapts to your device; adjusting any setting below fine-tunes it."
		)
	end

	local function resetDefault()
		Settings.Graphics.Ragdolls:set(true)
		Settings.Graphics.RagdollTimer:set(4)
		Settings.Graphics.BulletTracers:set(true)
		Settings.Sound.RagdollSounds:set(true)
		Settings.Graphics.Flinching:set(true)
		Settings.Graphics.HideNearbyPlayers:set(false)
		Settings.Graphics.HeadgearHeadshot:set(false)
		Settings.Graphics.ArmorDestroyEffect:set(true)
		Settings.Graphics.BulletHoles:set(true)
		Settings.Graphics.ShowMeleeHitboxes:set(false)
		Settings.Graphics.ZombieQuality:set(4)
		Settings.Graphics.ParticleQuality:set(4)
		Settings.Graphics.AnimatedTextures:set(DefaultSettings.Graphics.AnimatedTextures)
		Settings.Graphics.BulletShells:set(true)
		fn4(true)
		fn6(true)
		fn10(false)
		fn9(true)
		fn7(true)
		fn8(true)
		number(4)
		fn11(false)
		fn3(true)
		fn5(DefaultSettings.Graphics.AnimatedTextures)
		fn12(true)
		Settings.Graphics.ProceduralAnimations:set(true)
		fn13(false)
		Settings.Graphics.DisplayDamageIndicators:set(false)
		fn14(false)
		dropdown:set(dict[peek(Settings.Graphics.ZombieQuality)][1])
		containerDropdown:set(dict2[peek(Settings.Graphics.ParticleQuality)][1])

		if Settings.SetLobbyQualityTier then
			Settings.SetLobbyQualityTier("Auto")
		else
			Settings.Graphics.QualityTier:set("Auto")
		end
		Settings.SettingsChanged:Fire()
	end

	container:Button("RESET TO DEFAULT", "RESET", function()
		resetDefault()
	end, Color3.fromRGB(255, 73, 73), Color3.fromRGB(49, 49, 49), Color3.fromRGB(255, 73, 73))

	container.UIElements["RESET TO DEFAULT"].LayoutOrder = 999

	tab = result:Tab("MOBILE")

	local dict3 = {
		[1] = { "HOTBAR", 1 },
		[2] = { "SWAP", 2 },
		[3] = { "DPAD", 3 },
	}

	tab:Dropdown(
		"WEAPON SELECTION",
		dict3,
		dict3[peek(Settings.Controls.MobileSelectionMode)][1],
		function(p, _)
			Settings.Controls.MobileSelectionMode:set(p)
		end,
		"How weapons are selected on mobile."
	)

	tab:Toggle("AUTO SHOOT", peek(Settings.Controls.AutoShoot), function(p)
		Settings.Controls.AutoShoot:set(p)
	end, "Auto shoot an enemy by hovering over them.")

	tab:Toggle("AUTO JUMP", peek(Settings.Controls.AutoJump), function(p)
		Settings.Controls.AutoJump:set(p)
	end, "Automatically jump over obstacles.")

	tab:Toggle("DYNAMIC STAMINA UI", peek(Settings.Controls.DynamicStaminaUI), function(p)
		Settings.Controls.DynamicStaminaUI:set(p)
	end, "Move stamina ui to center when using melee.")

	tab:Toggle("SHOW EDIT BUTTON", peek(Settings.Controls.ShowEditButton), function(p)
		Settings.Controls.ShowEditButton:set(p)
	end, "Show the edit button on the mobile HUD.")

	tab:Number(
		"HOTBAR SCALE",
		peek(Settings.Controls.HotbarScale),
		function(p)
			Settings.Controls.HotbarScale:set(p)
		end,
		0.5,
		1.5,
		0.05
	)

	tab:Button("EDIT MOBILE CONTROLS", "EDIT", function()
		local HUDService = require(ReplicatedStorage.common:WaitForChild("HUDService"))
		local mobileControls = HUDService:GetElement("MobileControls")
		if mobileControls then
			setOpened(false)
			task.defer(function()
				mobileControls:EnterEditMode()
			end)
		end
	end)

	tab2 = result:Tab("CONTROLS")

	tab2:Number(
		"SENSITIVITY",
		peek(Settings.Controls.Sensitivity),
		function(p)
			Settings.Controls.Sensitivity:set(p)
		end,
		0,
		10,
		0.0001
	)

	tab2:Number(
		"ADS SENSITIVITY",
		peek(Settings.Controls.AimingSensitivity),
		function(p)
			Settings.Controls.AimingSensitivity:set(p)
		end,
		0,
		10,
		0.0001
	)

	local dict4 = {
		[1] = { "SWAP", 1 },
		[2] = { "DPAD", 2 },
	}

	local fn15 = tab2:Toggle(
		"SHOW CONTROL HINTS",
		peek(Settings.Controls.ShowControlHints),
		function(p)
			Settings.Controls.ShowControlHints:set(p)
		end,
		"Show contextual input hints on screen."
	)

	scope:Observer(Settings.Controls.ShowControlHints):onChange(function()
		fn15(peek(Settings.Controls.ShowControlHints))
	end)

	tab2:Dropdown(
		"GAMEPAD WEAPON SELECTION",
		dict4,
		dict4[peek(Settings.Controls.GamepadSelectionMode)][1],
		function(p, _)
			Settings.Controls.GamepadSelectionMode:set(p)
		end,
		"How weapons are selected on gamepad."
	)

	tab3 = result:Tab("CAMERA")

	tab3:Toggle("SCROLL WHEEL ZOOM", peek(Settings.Camera.ScrollWheelZoom), function(p)
		Settings.Camera.ScrollWheelZoom:set(p)
	end, "Use scroll wheel to zoom camera in and out.")

	local dict5 = {
		[1] = { "RIGHT", 1 },
		[2] = { "LEFT", 2 },
	}

	tab3:Dropdown(
		"THIRD PERSON SIDE",
		dict5,
		dict5[peek(Settings.Camera.ThirdPersonSide)][1],
		function(p, _)
			Settings.Camera.ThirdPersonSide:set(p)
		end,
		"Default shoulder side in third person."
	)

	tab3:Number(
		"MAX CAMERA DISTANCE",
		peek(Settings.Camera.MaxCameraDistance),
		function(p)
			Settings.Camera.MaxCameraDistance:set(p)
		end,
		1,
		10,
		1 / 9
	)

	tab3:Toggle("PINCH TO ZOOM", peek(Settings.Camera.PinchToZoom), function(p)
		Settings.Camera.PinchToZoom:set(p)
	end, "Allow pinch gesture to zoom on mobile.")

	tab4 = result:Tab("MAIN MENU")

	tab4:Toggle("TRADE ENABLED", peek(Settings.MainMenu.TradeEnabled), function(p)
		Settings.MainMenu.TradeEnabled:set(p)
	end, "Enable sending and receiving trade requests.")

	tab4:Toggle("SHOW LEVEL", peek(Settings.MainMenu.ShowLevel), function(p)
		Settings.MainMenu.ShowLevel:set(p)
	end, "Show level to other players in queues.")

	tab4:Toggle("SHOW STATS", peek(Settings.MainMenu.ShowStats), function(p)
		Settings.MainMenu.ShowStats:set(p)
	end, "Show stats to other players in queues.")

	tab5 = result:Tab("SOUND")

	local dict6 = {}
	for k, option in MainMenuThemes.Options do
		dict6[k] = { option.Label, option.Order }
	end

	tab5:Toggle("RAGDOLL SOUNDS", peek(Settings.Sound.RagdollSounds), function(p)
		Settings.Sound.RagdollSounds:set(p)
	end, "Zombies will play sounds when ragdolling.")

	tab5:Number(
		"MUSIC VOLUME",
		peek(Settings.Sound.MusicVolume),
		function(p)
			Settings.Sound.MusicVolume:set(p)
		end,
		0,
		10,
		0.01
	)

	tab5:Number(
		"VOICE VOLUME",
		peek(Settings.Sound.VoiceVolume),
		function(p)
			Settings.Sound.VoiceVolume:set(p)
		end,
		0,
		1,
		0.01
	)

	local mainMenuTheme = peek(Settings.Sound.MainMenuTheme)
	if not dict6[mainMenuTheme] then
		mainMenuTheme = DefaultSettings.Sound.MainMenuTheme
		Settings.Sound.MainMenuTheme:set(mainMenuTheme)
	end

	tab5:Dropdown(
		"MAIN MENU THEME",
		dict6,
		dict6[mainMenuTheme][1],
		function(p, _)
			Settings.Sound.MainMenuTheme:set(p)
		end,
		"The music that will play in the main menu."
	)

	local Binding = require("@self/Binding")
	local _section = Binding.CreateSection(result)

	local isStudio = game:GetService("RunService"):IsStudio()
	local p = Enum.KeyCode.P
	if isStudio then
		p = Enum.KeyCode.P
	end

	local icon
	local v = 0
	local lastTime
	Players.LocalPlayer:GetAttributeChangedSignal("ZBucksPickedUp"):Connect(function()
		if not icon then
			icon = Icon.new()
		end

		local now = tick()
		lastTime = now
		local zBucksPickedUp = Players.LocalPlayer:GetAttribute("ZBucksPickedUp")
		local v2 = v

		local sign = if zBucksPickedUp > v then 1 else -1

		while lastTime == now and v2 ~= zBucksPickedUp do
			v2 += sign
			v = v2
			icon:setLabel("Z$ " .. v2)
			task.wait(0.05)
		end
	end)

	local settingsIcon = Icon.new()
		:setImage(7059346373)
		:setLabel("Close", "selected")
		:setLabel("P", "deselected")
		:bindEvent("selected", function(object)
			if not setOpened(true) then
				task.defer(function()
					object:deselect()
				end)
			end
		end)
		:bindEvent("deselected", function(_)
			setOpened(false)
		end)
		:bindToggleKey(p)

	Settings.SettingsIcon = settingsIcon

	local result2 = Icon.new()
		:setLabel("FPS: 0")
		:setTextFont(Enum.Font.SourceSans)
		:align("Right")
		:lock()
		:setOrder(1)
		:bindEvent("selected", function(object)
			object:deselect()
		end)

	local result3 = Icon.new()
		:setLabel("CPU: 0")
		:align("Right")
		:lock()
		:setOrder(2)
		:bindEvent("selected", function(object)
			object:deselect()
		end)

	game:GetService("UserInputService").InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.Gamepad1 then
			settingsIcon:setLabel("", "deselected")
		elseif input.UserInputType == Enum.UserInputType.Keyboard then
			settingsIcon:setLabel("P", "deselected")
		end
	end)

	local result4 = Icon.new()
		:setLabel("0 ms")
		:align("Right")
		:lock()
		:setOrder(3)
		:bindEvent("selected", function(object)
			object:deselect()
		end)

	fn = function()
		result2:setEnabled(false)
		result3:setEnabled(false)
		result4:setEnabled(false)
	end
	if value then
		fn()
	end

	local RunService = game:GetService("RunService")
	local localPlayer = game:GetService("Players").LocalPlayer

	local count
	local startTime
	local clientCPULoad = 0
	local rounded
	local len = "FPS: 0"

	local RunService2 = game:GetService("RunService")
	local fn16 = RunService2:IsRunning() and time or os.clock

	local entry, result5
	local entries = {}

	local function HeartbeatUpdate()
		entry = fn16()
		for i = #entries, 1, -1 do
			entries[i + 1] = entries[i] >= entry - 1 and entries[i] or nil
		end

		entries[1] = entry
		len = tostring(math.floor(fn16() - result5 >= 1 and #entries or #entries / (fn16() - result5)))
	end

	result5 = fn16()
	RunService2.Heartbeat:Connect(HeartbeatUpdate)

	task.defer(function()
		local lastLabel, lastLabel2, lastLabel3
		while task.wait(0.5) do
			local label = "CPU: " .. clientCPULoad
			local label2 = "FPS: " .. len
			if label ~= lastLabel then
				result3:setLabel(label)
				lastLabel = label
			end
			if label2 ~= lastLabel2 then
				result2:setLabel(label2)
				lastLabel2 = label2
			end
			local serverLocation = workspace:GetAttribute("ServerLocation")
			if value then
				local rounded = math.ceil(localPlayer:GetNetworkPing() * 1000)

				local text = string.gsub(serverLocation or "", "[%.%s]+$", "")
				value:set(string.format("%s     %s%%     %s   %d ms", label2, label, text, rounded))
			end
			if serverLocation then
				local label3 = serverLocation .. math.ceil(localPlayer:GetNetworkPing() * 1000) .. " ms"
				if label3 ~= lastLabel3 then
					result4:setLabel(label3)
					lastLabel3 = label3
				end
			end
		end
	end)

	task.defer(function()
		while true do
			count = 60
			startTime = os.clock()

			while count > 0 do
				RunService.Heartbeat:Wait()
				count -= 1
			end

			local elapsed = os.clock() - startTime
			clientCPULoad = math.round((1 - 60 / elapsed / 60) * 100)
			rounded = math.round((1 - workspace:GetRealPhysicsFPS() / 60) * 100)

			if clientCPULoad + rounded < 1 then
				clientCPULoad = 0
			elseif clientCPULoad + rounded > 100 then
				clientCPULoad = 100
			else
				clientCPULoad += rounded
			end

			localPlayer:SetAttribute("ClientCPULoad", clientCPULoad)
			if fn2 and not GameState.Data.IsLobby then
				fn2()
			end
		end
	end)

	result:SetContainer(container)

	local function setMusicVolume(volume: number) -- 3 equivalent calls inferred from this helper
		local primary = game.SoundService:WaitForChild("Primary")
		local music = primary:WaitForChild("Music")

		music:SetAttribute("Volume", volume)

		if not GameState.Data.Variables.DefaultMusicEnabled then
			volume = 0
		end

		music.Volume = volume
	end

	setMusicVolume(peek(Settings.Sound.MusicVolume)) -- inferred equivalent call
	GameState.Signals.Variables.DefaultMusicEnabled:Connect(function()
		setMusicVolume(peek(Settings.Sound.MusicVolume)) -- inferred equivalent call
	end)

	Settings.SettingsChanged:Connect(function(settingPath, newValue)
		SettingsEvent:FireServer({
			Type = "SetSetting",
			SettingPath = settingPath,
			NewValue = newValue,
		})
		if typeof(settingPath) == "table" then
			if settingPath[1] == "Sound" and settingPath[2] == "MusicVolume" then
				setMusicVolume(newValue) -- inferred equivalent call
			end

			if settingPath[1] == "Graphics" and settingPath[2] == "ShowMeleeHitboxes" then
				workspace:SetAttribute("DebugMelee", if newValue == true then true else nil)
			end
		end
	end)
end

return Settings