local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local HUDService = require("@game/ReplicatedStorage/common/HUDService")
local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")
local StatusEffect_Util = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/StatusEffect_Util")
local statusEffectLibrary = require("@game/ReplicatedStorage/common/statusEffectLibrary")

local PlayerStatusBar = {}
PlayerStatusBar.IsShowing = false

local playerStatusBarGui
local playerStatusBar
local healthUI
local object
local currentImage
local v
local currentStatusContainer

local function getIconSize(): number -- 1 equivalent call inferred from this helper
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then 24 else 36
end

local function updatePosition()
	if not playerStatusBar then
		return
	end

	local xOffset = 20
	local healthUIFrame = healthUI and healthUI.Enabled and healthUI:FindFirstChild("Frame")
	if healthUIFrame and healthUIFrame:IsA("GuiObject") then
		xOffset = healthUIFrame.AbsolutePosition.X + healthUIFrame.AbsoluteSize.X + 8
	end
	playerStatusBar.Position = UDim2.new(0, xOffset, 1, -20)
end

local function watchHealthUI(instance)
	healthUI = instance:WaitForChild("HealthUI", 30)
	if not healthUI then
		return
	end

	healthUI:GetPropertyChangedSignal("Enabled"):Connect(updatePosition)
	local frame = healthUI:WaitForChild("Frame", 30)
	if frame and frame:IsA("GuiObject") then
		frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(updatePosition)
		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(updatePosition)
	end
	updatePosition()
end

local function bindTooltip(image)
	if not object or not image:IsA("ImageLabel") then
		return
	end
	local entry = statusEffectLibrary[image.Name]
	if not entry or not entry.Description or entry.Description == "" then
		return
	end

	local function show(flag: boolean?)
		currentImage = image

		local potency = currentStatusContainer and currentStatusContainer:GetPotency(image.Name)
		local display = StatusEffect_Util.GetDisplay(image.Name, potency) or entry
		object:Show({
			Button = image,
			Tooltip = display.Description,
			Title = display.Name or image.Name,
			Image = if display.Icon ~= "" then display.Icon else nil,
			Color = display.Color,
		}, flag)
	end

	image.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			show()
		elseif input.UserInputType == Enum.UserInputType.Touch then
			v = { Icon = image, Input = input, Position = input.Position, Time = os.clock() }
		end
	end)
	image.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			if currentImage == image then
				currentImage = nil
				object:Hide()
			end
			return
		end

		local v2 = v
		if not v2 or v2.Input ~= input or v2.Icon ~= image then
			return
		end
		v = nil

		if os.clock() - v2.Time <= 0.4 and (input.Position - v2.Position).Magnitude <= 10 then
			show(true)
		end
	end)
end

local function setupTooltips()
	local richText = game.ReplicatedStorage.common:FindFirstChild("RichText")
	local tooltipController = richText and richText:FindFirstChild("TooltipController")
	if not tooltipController then
		return
	end

	local tooltipOverlay = Instance.new("Frame")
	tooltipOverlay.Name = "TooltipOverlay"
	tooltipOverlay.BackgroundTransparency = 1
	tooltipOverlay.BorderSizePixel = 0
	tooltipOverlay.Active = false
	tooltipOverlay.Position = UDim2.fromOffset(8, 8)
	tooltipOverlay.Size = UDim2.new(1, -16, 1, -16)
	tooltipOverlay.ZIndex = 100
	tooltipOverlay.Parent = playerStatusBarGui

	object = require(tooltipController).new(playerStatusBar, {
		TooltipOverlay = tooltipOverlay,
		TooltipZIndex = 101,
	})

	playerStatusBar.ChildAdded:Connect(bindTooltip)

	playerStatusBar.ChildRemoved:Connect(function(child)
		if child == currentImage then
			currentImage = nil
			object:Hide()
		end
	end)
end

local function initialize()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local iconSize = getIconSize() -- inferred equivalent call
	playerStatusBarGui = Instance.new("ScreenGui")
	playerStatusBarGui.Name = "PlayerStatusBarGui"
	playerStatusBarGui.ResetOnSpawn = false
	playerStatusBarGui.IgnoreGuiInset = true
	playerStatusBarGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	playerStatusBarGui.Enabled = false

	playerStatusBar = Instance.new("Frame")
	playerStatusBar.Name = "PlayerStatusBar"
	playerStatusBar.AnchorPoint = Vector2.new(0, 1)
	playerStatusBar.Size = UDim2.fromOffset(0, iconSize)
	playerStatusBar.AutomaticSize = Enum.AutomaticSize.XY
	playerStatusBar.BackgroundTransparency = 1
	playerStatusBar.Parent = playerStatusBarGui

	local uiGridLayout = Instance.new("UIGridLayout")
	uiGridLayout.CellSize = UDim2.fromOffset(iconSize, iconSize)
	uiGridLayout.CellPadding = UDim2.fromOffset(8, 8)
	uiGridLayout.FillDirection = Enum.FillDirection.Horizontal
	uiGridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiGridLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiGridLayout.StartCorner = Enum.StartCorner.BottomLeft
	uiGridLayout.FillDirectionMaxCells = 8
	uiGridLayout.Parent = playerStatusBar

	updatePosition()
	playerStatusBarGui.Parent = playerGui
	setupTooltips()
	task.spawn(watchHealthUI, playerGui)

	task.spawn(function()
		local result = PlayerHandler:WaitForPlayerState(Players.LocalPlayer)
		local statusContainer = result and result.StatusContainer
		if statusContainer then
			currentStatusContainer = statusContainer
			StatusEffect_Util.BindIconFrame(statusContainer, playerStatusBar)
		end
	end)
end

local flag = false

function PlayerStatusBar:Show()
	if not flag then
		flag = true
		initialize()
	end
	if playerStatusBarGui then
		playerStatusBarGui.Enabled = true
	end
	PlayerStatusBar.IsShowing = true
end

function PlayerStatusBar:Hide()
	if playerStatusBarGui then
		playerStatusBarGui.Enabled = false
	end
	PlayerStatusBar.IsShowing = false
end

return PlayerStatusBar