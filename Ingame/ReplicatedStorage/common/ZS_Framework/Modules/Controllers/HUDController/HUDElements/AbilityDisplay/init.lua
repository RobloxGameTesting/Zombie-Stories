local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scoped = Fusion.scoped
local peek = Fusion.peek

local HUDService = require("@game/ReplicatedStorage/common/HUDService")
local LocalPlayerController = require(game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.LocalPlayerController)
local BindUtil = require("@game/ReplicatedStorage/common/BindUtil")
local Settings = require("@game/ReplicatedStorage/common/Settings")
local Objectives = require("./Objectives")
local StaminaDisplay = require("./StaminaDisplay")

local AbilityUI = require("@self/Components/AbilityUI")

local byGamepadType = {
	xbox = {
		[Enum.KeyCode.ButtonR1] = "RB",
		[Enum.KeyCode.ButtonL1] = "LB",
		[Enum.KeyCode.ButtonR2] = "RT",
		[Enum.KeyCode.ButtonL2] = "LT",
		[Enum.KeyCode.ButtonA] = "A",
		[Enum.KeyCode.ButtonB] = "B",
		[Enum.KeyCode.ButtonX] = "X",
		[Enum.KeyCode.ButtonY] = "Y",
	},
	ps = {
		[Enum.KeyCode.ButtonR1] = "R1",
		[Enum.KeyCode.ButtonL1] = "L1",
		[Enum.KeyCode.ButtonR2] = "R2",
		[Enum.KeyCode.ButtonL2] = "L2",
		[Enum.KeyCode.ButtonA] = "X",
		[Enum.KeyCode.ButtonB] = "O",
		[Enum.KeyCode.ButtonX] = "□",
		[Enum.KeyCode.ButtonY] = "△",
	},
}

local function getGamepadType(): string -- 1 equivalent call inferred from this helper
	local str = UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA)
	if str == "ButtonCross" then
		return "ps"
	end
	return "xbox"
end

local function getOffHandKeyLabel()
	local inputMethod = BindUtil.getInputMethod()
	if inputMethod == "Touch" then
		return "[TAP]"
	end

	local binds = Settings.Controls and Settings.Controls.Binds
	local offHandUse = binds and binds.OffHandUse
	if not offHandUse then
		return inputMethod == "Gamepad" and "[RB]" or "[F]"
	end

	if inputMethod == "Gamepad" then
		local gamepadType = getGamepadType() -- inferred equivalent call
		local entry = byGamepadType[gamepadType]
		local gamepad = offHandUse.Gamepad
		if gamepad and entry then
			return "[" .. (entry[gamepad] or gamepad.Name) .. "]"
		end
		return gamepadType == "ps" and "[R1]" or "[RB]"
	end
	local keyboard = offHandUse.Keyboard
	if keyboard then
		return "[" .. keyboard.Name .. "]"
	end
	return "[F]"
end

local scope = scoped(Fusion)

local percentage = scope:Value(1)
local isReady = scope:Value(false)
local isActivating = scope:Value(false)
local activationProgress = scope:Value(0)
local isActive = scope:Value(false)
local durationRemaining = scope:Value(1)
local staminaPlacement = scope:Value("side")
local isMobile = scope:Value(false)
local isGamepad = scope:Value(false)
local visible = scope:Value(false)
local objectiveListSizeY = scope:Value(0)
local ammoHudWidth = scope:Value(0)
local state = scope:Value(true)
local customPosition = scope:Value(nil)
local staminaFramePosition = scope:Value(Vector2.new(0, 0))
local staminaFrameSize = scope:Value(Vector2.new(0, 0))
local abilityImage = scope:Value("rbxassetid://18494319766")
local ammoCount = scope:Value(0)
local scopeState = scope:Value(0)
local uiScale = scope:Value(1)
local readyLabelText = scope:Value(getOffHandKeyLabel())

local byName = {
	Focus = "rbxassetid://18494319766",
	AmmoBox = "rbxassetid://18494323513",
	Medkit = "rbxassetid://18494325361",
}

local LocalPlayer = Players.LocalPlayer
local currentFocusAbility
local config
local v
local config2
local currentFoundItem
local kind = "none"
local lastTime = 0
local lastTime2 = 0
local lastTime3 = 0

local flag = false
local v2 = 0
local ammoUI
local WeaponController

local abilityUI = AbilityUI({
	scope = scope,
	percentage = percentage,
	isReady = isReady,
	isActivating = isActivating,
	activationProgress = activationProgress,
	isActive = isActive,
	durationRemaining = durationRemaining,
	staminaPlacement = staminaPlacement,
	isMobile = isMobile,
	isGamepad = isGamepad,
	visible = visible,
	abilityImage = abilityImage,
	objectiveListSizeY = objectiveListSizeY,
	ammoHudWidth = ammoHudWidth,
	staminaFramePosition = staminaFramePosition,
	staminaFrameSize = staminaFrameSize,
	ammoCount = ammoCount,
	customPosition = customPosition,
	uiScale = uiScale,
	readyLabelText = readyLabelText,
	onActivatePressed = function()
		if WeaponController then
			WeaponController:UseOffHand()
		end
	end,
})

local screenGui = abilityUI.screenGui
local blueGlowImage = abilityUI.blueGlowImage
local mainFrame = abilityUI.mainFrame

scope:Observer(state):onChange(function()
	local currentState = peek(state)
	local currentVisible = peek(visible)
	screenGui.Enabled = currentState and currentVisible
end)

scope:Observer(visible):onChange(function()
	local currentState = peek(state)
	local currentVisible = peek(visible)
	screenGui.Enabled = currentState and currentVisible
end)

screenGui.Enabled = peek(state) and peek(visible)

local abilityReady = Instance.new("Sound")
abilityReady.Name = "AbilityReady"
abilityReady.SoundId = "rbxassetid://9039999622"
abilityReady.Parent = screenGui

local tweenInfo = TweenInfo.new(0.01, Enum.EasingStyle.Linear)
local tweenInfo2 = TweenInfo.new(0.4, Enum.EasingStyle.Linear)
local tween = TweenService:Create(blueGlowImage, tweenInfo, { ImageTransparency = 0 })
local blueGlowImageTween = TweenService:Create(blueGlowImage, tweenInfo2, { ImageTransparency = 1 })

tween.Completed:Connect(function()
	blueGlowImageTween:Play()
end)

local function flashWheel() -- 1 equivalent call inferred from this helper
	tween:Play()
end

local function switchToFocusDisplay()
	if not currentFocusAbility then
		visible:set(false)
		kind = "none"
		return
	end

	kind = "focus"
	abilityImage:set("rbxassetid://18494319766")
	visible:set(true)

	if flag then
		if config and config:IsFullyActivated() then
			isActive:set(true)
			isActivating:set(false)

			local remainingTime = config:GetRemainingTime() or 0
			local duration = config:GetDuration() or 19
			local clamped = math.clamp(remainingTime / duration, 0, 1)
			durationRemaining:set(clamped)
		end

		flag = false
	end

	ammoCount:set(0)
end

local function switchToTwoHandedDisplay(options)
	if not options then
		if currentFocusAbility then
			switchToFocusDisplay()
		else
			visible:set(false)
			kind = "none"
		end
		return
	end

	if kind == "focus" and peek(isActive) then
		flag = true
	end

	v = options
	config2 = options.Config
	kind = "twohanded"

	isActive:set(false)
	isActivating:set(false)

	local name = options.Name or "AmmoBox"
	abilityImage:set(byName[name] or "rbxassetid://18494323513")
	visible:set(true)

	local ammo = options.Ammo or 0
	local configAmmo = options.Config.Ammo or 3
	percentage:set(ammo / configAmmo)
	ammoCount:set(ammo)
	durationRemaining:set(1)
end

local function updateAbilityState()
	local v3 = if kind == "twohanded" then v else currentFocusAbility

	if not v3 then
		visible:set(false)
		return
	end

	local ammo = v3.Ammo or 0
	local flag = ammo > 0

	if kind == "twohanded" then
		local configAmmo = v3.Config.Ammo or 3
		percentage:set(ammo / configAmmo)

		ammoCount:set(ammo)
	else
		if flag then
			percentage:set(1)
		else
			percentage:set(peek(scopeState))
		end

		ammoCount:set(0)
	end

	local currentIsReady = peek(isReady)
	local v4 = flag and not peek(isActivating) and not peek(isActive)
	isReady:set(v4)

	if v4 and not currentIsReady and flag then
		flashWheel() -- inferred equivalent call
		abilityReady:Play()
	end
end

local function updateFocusState()
	if kind ~= "focus" then return end
	updateAbilityState()
end

local function updateTwoHandedState()
	if kind ~= "twohanded" then return end
	updateAbilityState()
end

local function updateMobilePlacement()
	local inputMethod = BindUtil.getInputMethod()
	if inputMethod == "Touch" then
		isMobile:set(true)
		isGamepad:set(false)

		if not ammoUI then
			local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
			if playerGui then
				ammoUI = playerGui:FindFirstChild("AmmoUI")
			end
		end
		if ammoUI then
			local ammo = ammoUI:FindFirstChild("Ammo")
			if ammo then
				ammoHudWidth:set(ammo.AbsoluteSize.X)
			end
		end
	elseif inputMethod == "Gamepad" then
		isMobile:set(false)
		isGamepad:set(true)
	else
		isMobile:set(false)
		isGamepad:set(false)
	end
	readyLabelText:set(getOffHandKeyLabel())
end

local AbilityDisplay = {}
AbilityDisplay.IsShowing = true

function AbilityDisplay:GetMainFrame()
	return mainFrame
end

function AbilityDisplay:SetCustomPosition(customPosition2: UDim2?)
	customPosition:set(customPosition2)
end

function AbilityDisplay:SetUIScale(uiScale2: number)
	uiScale:set(uiScale2)
end

function AbilityDisplay:Show()
	state:set(true)
	AbilityDisplay.IsShowing = true
end

function AbilityDisplay:Hide()
	state:set(false)
	AbilityDisplay.IsShowing = false
end

function AbilityDisplay:SetStaminaPlacement(staminaPlacement2: string)
	staminaPlacement:set(staminaPlacement2)
end

function AbilityDisplay:SetFocusAbility(focusAbility)
	currentFocusAbility = focusAbility
	if focusAbility then
		config = focusAbility.Config

		if kind ~= "twohanded" then
			switchToFocusDisplay()
			updateAbilityState()
		end
	else
		config = nil

		if kind == "focus" then
			visible:set(false)
			kind = "none"
			isActivating:set(false)
			isActive:set(false)
		end
	end
end

function AbilityDisplay:SetTwoHandedAbility(twoHandedAbility)
	if twoHandedAbility and twoHandedAbility.Config and twoHandedAbility.Config.IsTwoHandedAbility then
		switchToTwoHandedDisplay(twoHandedAbility)
		updateAbilityState()
	else
		v = nil
		config2 = nil
		if currentFocusAbility then
			switchToFocusDisplay()
			updateAbilityState()
		elseif currentFoundItem and currentFoundItem.Ammo and currentFoundItem.Ammo > 0 then
			switchToTwoHandedDisplay(currentFoundItem)
			updateAbilityState()
		else
			visible:set(false)
			kind = "none"

			isActivating:set(false)
			isActive:set(false)
		end
	end
end

function AbilityDisplay:UpdateAmmo()
	updateAbilityState()
end

function AbilityDisplay:StartActivating()
	isActivating:set(true)
	activationProgress:set(0)
	if kind == "twohanded" then
		lastTime3 = os.clock()
	else
		lastTime = os.clock()
	end
end

function AbilityDisplay:CancelActivating()
	isActivating:set(false)
	activationProgress:set(0)
	updateAbilityState()
end

function AbilityDisplay:SetActive(active: boolean)
	if active then
		isActivating:set(false)
		isActive:set(true)
		durationRemaining:set(1)
		lastTime2 = os.clock()

		flag = false
		v2 = 0
	else
		isActive:set(false)
		durationRemaining:set(0)

		flag = false
		v2 = 0
		updateAbilityState()
	end
	if WeaponController and kind == "focus" then
		WeaponController:OffHandItemComplete()
	end
end

local renderSteppedConnection

local function startRenderLoop() -- 2 equivalent calls inferred from this helper
	if renderSteppedConnection then return end

	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if peek(isActivating) then
			local elapsed, v

			if kind == "twohanded" then
				elapsed = os.clock() - lastTime3
				v = 1.5
			else
				elapsed = os.clock() - lastTime
				v = 1
			end
			local progress = math.clamp(elapsed / v, 0, 1)
			activationProgress:set(progress)
		end

		if peek(isActive) and kind == "focus" and config then
			local remainingTime = config:GetRemainingTime() or 0
			local duration = config:GetDuration() or 19
			local clamped = math.clamp(remainingTime / duration, 0, 1)
			durationRemaining:set(clamped)

			if clamped <= 0 then
				AbilityDisplay:SetActive(false)
			end
		end
	end)
end

local function stopRenderLoop() -- 2 equivalent calls inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
end

scope:Observer(isActivating):onChange(function()
	if peek(isActivating) or peek(isActive) then
		startRenderLoop() -- inferred equivalent call
	elseif not peek(isActivating) and not peek(isActive) then
		stopRenderLoop() -- inferred equivalent call
	end
end)

scope:Observer(isActive):onChange(function()
	if peek(isActivating) or peek(isActive) then
		startRenderLoop() -- inferred equivalent call
	elseif not peek(isActivating) and not peek(isActive) then
		stopRenderLoop() -- inferred equivalent call
	end
end)

BindUtil.InputMethodChanged:Connect(function(_: string)
	updateMobilePlacement()
end)

Settings.SettingsChanged:Connect(function(list)
	if list and list[1] == "Controls" and list[2] == "Binds" and list[3] == "OffHandUse" then
		readyLabelText:set(getOffHandKeyLabel())
	end
end)

StaminaDisplay.PlacementChanged:Connect(function(p: string)
	staminaPlacement:set(p)
end)

staminaPlacement:set(StaminaDisplay:GetPlacement())

local staminaDisplayMainFrame = StaminaDisplay:GetMainFrame()
local function updateStaminaFrameState() -- 1 equivalent call inferred from this helper
	staminaFramePosition:set(staminaDisplayMainFrame.AbsolutePosition)
	staminaFrameSize:set(staminaDisplayMainFrame.AbsoluteSize)
end

staminaDisplayMainFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateStaminaFrameState)
staminaDisplayMainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateStaminaFrameState)
updateStaminaFrameState() -- inferred equivalent call

local guiList = Objectives:GetGuiList()
guiList:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if peek(isMobile) then
		objectiveListSizeY:set(guiList.AbsoluteSize.Y)
	end
end)

task.spawn(function()
	WeaponController = require(game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.WeaponController)

	WeaponController.InventoryChanged:Connect(function(items)
		local focusAbility
		local foundItem

		for _, item in items do
			if item.Config then
				if item.Name == "Focus" then
					focusAbility = item
				elseif item.Config.IsTwoHandedAbility and item.Ammo and item.Ammo > 0 and not foundItem then
					foundItem = item
				end
			end
		end

		currentFoundItem = foundItem

		AbilityDisplay:SetFocusAbility(focusAbility)

		if not focusAbility and foundItem and kind ~= "twohanded" then
			switchToTwoHandedDisplay(foundItem)
			updateAbilityState()
		elseif not focusAbility and not foundItem and kind ~= "twohanded" then
			visible:set(false)
			kind = "none"
		end
	end)

	WeaponController.WeaponEquipped:Connect(function(twoHandedAbility)
		if twoHandedAbility and twoHandedAbility.Config and twoHandedAbility.Config.IsTwoHandedAbility then
			AbilityDisplay:SetTwoHandedAbility(twoHandedAbility)
		elseif kind == "twohanded" then
			AbilityDisplay:SetTwoHandedAbility(nil)
		end
	end)

	WeaponController.WeaponUnequipped:Connect(function()
		if kind == "twohanded" then
			AbilityDisplay:SetTwoHandedAbility(nil)
		end
	end)

	WeaponController.AmmoChanged:Connect(function()
		updateAbilityState()
	end)

	local net = ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")
	net.OnClientEvent:Connect(function(kind2, p)
		if kind2 == "FocusMeter" then
			scopeState:set(p)
			if kind == "focus" then
				updateAbilityState()
			end
		end
	end)
end)

task.spawn(function()
	local lastFocusEnabled = LocalPlayerController.FocusEnabled
	local lastIsActivating = false
	local lastIsActivating2 = false

	RunService.Heartbeat:Connect(function()
		local focusEnabled = LocalPlayerController.FocusEnabled

		if focusEnabled ~= lastFocusEnabled then
			lastFocusEnabled = focusEnabled

			if kind == "focus" then
				if focusEnabled then
					AbilityDisplay:SetActive(true)
				else
					AbilityDisplay:SetActive(false)
				end
			elseif kind == "twohanded" and not focusEnabled then
				flag = false
				v2 = 0
			end
		end

		if config and kind == "focus" then
			local isActivating = config:IsActivating()

			if isActivating ~= lastIsActivating then
				lastIsActivating = isActivating

				if isActivating then
					AbilityDisplay:StartActivating()
				elseif not peek(isActive) then
					AbilityDisplay:CancelActivating()
				end
			end
		end

		if config2 and kind == "twohanded" then
			local isActivating = config2:IsActivating() or false

			if isActivating ~= lastIsActivating2 then
				lastIsActivating2 = isActivating

				if isActivating then
					AbilityDisplay:StartActivating()
				else
					AbilityDisplay:CancelActivating()

					updateAbilityState()
				end
			end
		end
	end)
end)

updateMobilePlacement()

task.spawn(function()
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	local playerGuiAmmoUI = playerGui:WaitForChild("AmmoUI", 10)
	if playerGuiAmmoUI then
		ammoUI = playerGuiAmmoUI
		local ammo = playerGuiAmmoUI:FindFirstChild("Ammo")
		if ammo then
			if peek(isMobile) then
				ammoHudWidth:set(ammo.AbsoluteSize.X)
			end

			ammo:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				if peek(isMobile) then
					ammoHudWidth:set(ammo.AbsoluteSize.X)
				end
			end)
		end
	end
end)

return AbilityDisplay