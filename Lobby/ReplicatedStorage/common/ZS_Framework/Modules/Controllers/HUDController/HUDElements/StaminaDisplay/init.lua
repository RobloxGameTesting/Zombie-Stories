local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scoped = Fusion.scoped
local peek = Fusion.peek

local HUDService = require("@game/ReplicatedStorage/common/HUDService")
local LocalPlayerController = require(game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.LocalPlayerController)
local BindUtil = require("@game/ReplicatedStorage/common/BindUtil")
local Objectives = require("./Objectives")
local Signal = require("@game/ReplicatedStorage/common/Signal")

local StaminaUI = require("@self/Components/StaminaUI")

local scope = scoped(Fusion)

local percentage = scope:Value(1)
local placement = scope:Value("side")
local isMobile = scope:Value(false)
local isDecreasing = scope:Value(false)
local decreaseStartTheta = scope:Value(0)
local showChargeReady = scope:Value(false)
local requiredFlashActive = scope:Value(false)
local requiredAmount = scope:Value(0)
local staminaText = scope:Value("100")
local objectiveListSizeY = scope:Value(0)
local ammoHudWidth = scope:Value(0)
local decreaseLeftTransparency = scope:Value(1)
local decreaseRightTransparency = scope:Value(1)
local requiredLeftTransparency = scope:Value(1)
local requiredRightTransparency = scope:Value(1)
local state = scope:Value(true)
local customPosition = scope:Value(nil)
local dynamicStaminaEnabled = scope:Value(true)
local uiScale = scope:Value(1)

local LocalPlayer = Players.LocalPlayer
local v = 100
local now = os.clock()
local ammoUI

local staminaUI = StaminaUI({
	scope = scope,
	percentage = percentage,
	placement = placement,
	isMobile = isMobile,
	isDecreasing = isDecreasing,
	decreaseStartTheta = decreaseStartTheta,
	showChargeReady = showChargeReady,
	requiredFlashActive = requiredFlashActive,
	requiredAmount = requiredAmount,
	staminaText = staminaText,
	objectiveListSizeY = objectiveListSizeY,
	decreaseLeftTransparency = decreaseLeftTransparency,
	decreaseRightTransparency = decreaseRightTransparency,
	requiredLeftTransparency = requiredLeftTransparency,
	requiredRightTransparency = requiredRightTransparency,
	ammoHudWidth = ammoHudWidth,
	customPosition = customPosition,
	dynamicStaminaEnabled = dynamicStaminaEnabled,
	uiScale = uiScale,
})

local screenGui = staminaUI.screenGui
local blueGlowImage = staminaUI.blueGlowImage
local mainFrame = staminaUI.mainFrame

scope:Observer(state):onChange(function()
	screenGui.Enabled = peek(state)
end)

local readyCharge = Instance.new("Sound")
readyCharge.Name = "readyCharge"
readyCharge.SoundId = "rbxassetid://9039999622"
readyCharge.Parent = screenGui

local function getMaxStamina() -- 2 equivalent calls inferred from this helper
	return 100
		* (LocalPlayer:GetAttribute("Skill_StaminaMaxMult") or 1)
		* (LocalPlayer:GetAttribute("RunMod_StaminaMaxMult") or 1)
end

local function updateStaminaLabel(p: number?) -- 3 equivalent calls inferred from this helper
	v = p or v
	staminaText:set(string.format("%d", math.ceil(v)))
end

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

local function setPercentage(value: number)
	value = math.clamp(value, 0, 1)
	local currentPercentage = peek(percentage)

	if value < currentPercentage and not peek(isDecreasing) then
		isDecreasing:set(true)
		decreaseStartTheta:set((1 - currentPercentage) * 360)

		decreaseLeftTransparency:set(0)
		decreaseRightTransparency:set(0)
	elseif value > currentPercentage then
		if value == 1 then
			flashWheel() -- inferred equivalent call
		end
		if peek(isDecreasing) then
			isDecreasing:set(false)

			decreaseLeftTransparency:set(1)
			decreaseRightTransparency:set(1)
		end
	end

	percentage:set(value)
end

local function updateMobilePlacement()
	local inputMethod = BindUtil.getInputMethod()
	if inputMethod == "Touch" then
		isMobile:set(true)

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
	else
		isMobile:set(false)
	end
end

local StaminaDisplay = {}
StaminaDisplay.IsShowing = true
StaminaDisplay.PlacementChanged = Signal.new()

function StaminaDisplay:Show()
	state:set(true)
	StaminaDisplay.IsShowing = true
end

function StaminaDisplay:Hide()
	state:set(false)
	StaminaDisplay.IsShowing = false
end

function StaminaDisplay:SetPercentage(percentage: number)
	setPercentage(percentage)
end

function StaminaDisplay:SetPlacement(isCenter: boolean)
	local text = isCenter and "center" or "side"
	local currentPlacement = peek(placement)
	placement:set(text)
	if text ~= currentPlacement then
		StaminaDisplay.PlacementChanged:Fire(text)
	end
end

function StaminaDisplay:GetPlacement()
	return peek(placement)
end

function StaminaDisplay:GetMainFrame()
	return mainFrame
end

function StaminaDisplay:SetCustomPosition(customPosition2: UDim2?)
	customPosition:set(customPosition2)
end

function StaminaDisplay:SetDynamicStaminaEnabled(dynamicStaminaEnabled2: boolean)
	dynamicStaminaEnabled:set(dynamicStaminaEnabled2)
end

function StaminaDisplay:SetUIScale(uiScale2: number)
	uiScale:set(uiScale2)
end

function StaminaDisplay:MobileActivated()
	isMobile:set(true)
	StaminaDisplay:SetPlacement(peek(placement) == "center")
end

function StaminaDisplay:MobileDeactivated()
	isMobile:set(false)
end

function StaminaDisplay:ChargeReady()
	readyCharge:Play()
	showChargeReady:set(true)
end

function StaminaDisplay:ChargeNotReady()
	showChargeReady:set(false)
end

function StaminaDisplay:FlashRequired(p: number)
	if os.clock() > now then
		now = os.clock() + 3

		requiredAmount:set(p)
		requiredFlashActive:set(true)

		requiredLeftTransparency:set(1)
		requiredRightTransparency:set(1)
		task.delay(0.01, function()
			requiredLeftTransparency:set(0)
			requiredRightTransparency:set(0)
		end)

		task.delay(0.5, function()
			requiredLeftTransparency:set(1)
			requiredRightTransparency:set(1)
			task.delay(0.25, function()
				requiredLeftTransparency:set(0)
				requiredRightTransparency:set(0)
				task.delay(0.5, function()
					requiredLeftTransparency:set(1)
					requiredRightTransparency:set(1)
					task.delay(0.25, function()
						requiredFlashActive:set(false)
					end)
				end)
			end)
		end)
	end
end

LocalPlayerController.StaminaChanged:Connect(function(p: number)
	local maxStamina = getMaxStamina() -- inferred equivalent call
	StaminaDisplay:SetPercentage(p / maxStamina)
	updateStaminaLabel(p) -- inferred equivalent call
end)

LocalPlayer:GetAttributeChangedSignal("Skill_StaminaMaxMult"):Connect(function()
	updateStaminaLabel() -- inferred equivalent call
	StaminaDisplay:SetPercentage(v / getMaxStamina()) -- inferred equivalent call
end)

BindUtil.InputMethodChanged:Connect(function(_: string)
	updateMobilePlacement()
end)

local guiList = Objectives:GetGuiList()
guiList:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if peek(isMobile) then
		objectiveListSizeY:set(guiList.AbsoluteSize.Y)
	end
end)

updateStaminaLabel(v) -- inferred equivalent call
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

return StaminaDisplay