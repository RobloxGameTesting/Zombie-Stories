local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)
local ModifierData = require(ReplicatedStorage.common.ZS_Shared.Data.ModifierData)
local ModifierUtil = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierUtil)
local ModifierTooltip = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierTooltip)
local HUDService = require("@game/ReplicatedStorage/common/HUDService")

local scoped = Fusion.scoped

local ActiveModifierIcons = {}
ActiveModifierIcons.IsShowing = false

local scope
local scoreboard
local frame

local visible
local value
local flag = true

local function isMobile() -- 1 equivalent call inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function getIconSize(): number -- 3 equivalent calls inferred from this helper
	if isMobile() then -- inferred equivalent call
		return 16
	end
	return 32
end

local function getMaxIconsPerRow(): number -- 2 equivalent calls inferred from this helper
	return 8
end

local function isInGameplayPlace(): boolean -- 3 equivalent calls inferred from this helper
	return not GameState.Data.IsLobby
end

local function createModifierIcon(name: string)
	local modifierData = ModifierData[name]
	if not modifierData then
		return nil
	end

	local modifierIcon = ModifierUtil.GetModifierIcon(name)
	if not modifierIcon then
		return nil
	end
	local iconSize = getIconSize() -- inferred equivalent call
	return scope:New("ImageButton")({
		Name = name,
		Size = UDim2.fromOffset(iconSize, iconSize),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = modifierIcon,
		ScaleType = Enum.ScaleType.Fit,
		ImageTransparency = 0,
	})
end

local function updatePosition() -- 3 equivalent calls inferred from this helper
	local header = scoreboard and scoreboard:FindFirstChild("Header")
	if not frame or not header then
		return
	end

	local yScale = header.Position.Y.Scale - header.Size.Y.Scale
	frame.Position = UDim2.new(0.5, 0, yScale, -8)
end

local function updateIcons()
	if not frame then
		return
	end

	local uiGridLayout = frame:FindFirstChild("UIGridLayout")
	if uiGridLayout then
		local iconSize = getIconSize() -- inferred equivalent call
		local maxIconsPerRow = getMaxIconsPerRow() -- inferred equivalent call
		uiGridLayout.CellSize = UDim2.fromOffset(iconSize, iconSize)
		uiGridLayout.FillDirectionMaxCells = maxIconsPerRow
	end

	for _, guiObject in pairs(frame:GetChildren()) do
		if guiObject:IsA("GuiObject") and guiObject.Name ~= "UIGridLayout" then
			guiObject:Destroy()
		end
	end

	if not isInGameplayPlace() then -- inferred equivalent call
		visible:set(false)
		return
	end

	if not flag then
		visible:set(false)
		return
	end

	local activeModifiers = GameState.Data.ActiveModifiers or {}

	if not activeModifiers or next(activeModifiers) == nil then
		visible:set(false)
		return
	end

	local flag2 = false
	for k, activeModifier in pairs(activeModifiers) do
		if activeModifier then
			local modifierIcon = createModifierIcon(k)
			if modifierIcon then
				modifierIcon.Parent = frame
				flag2 = true

				ModifierTooltip.bindHover(modifierIcon, function()
					return ModifierData[k]
				end)
			end
		end
	end

	visible:set(flag2)
	updatePosition() -- inferred equivalent call
end

local function initialize()
	if not isInGameplayPlace() then -- inferred equivalent call
		return
	end

	scope = scoped(Fusion)

	ModifierTooltip.init()

	visible = scope:Value(false)
	value = scope:Value(GameState.Data.ActiveModifiers or {})
	local iconSize = getIconSize() -- inferred equivalent call
	local maxIconsPerRow = getMaxIconsPerRow() -- inferred equivalent call
	frame = scope:New("Frame")({
		Name = "ActiveModifierIcons",
		Visible = visible,
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(0, iconSize),
		Position = UDim2.fromScale(0.5, 0.175),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,

		[Fusion.Children] = {
			scope:New("UIGridLayout")({
				Name = "UIGridLayout",
				CellSize = UDim2.fromOffset(iconSize, iconSize),
				CellPadding = UDim2.fromOffset(4, 4),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				SortOrder = Enum.SortOrder.LayoutOrder,
				StartCorner = Enum.StartCorner.BottomLeft,
				FillDirectionMaxCells = maxIconsPerRow,
			}),
		},
	})

	if GameState.Signals.ActiveModifiers then
		GameState.Signals.ActiveModifiers:Connect(function(p)
			value:set(p)
			updateIcons()
		end)
	else
		warn("ActiveModifierIcons: GameState.Signals.ActiveModifiers not found")
	end

	task.spawn(function()
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		scoreboard = playerGui:WaitForChild("HUDOverlay"):WaitForChild("Scoreboard")
		local header = scoreboard:WaitForChild("Header")
		header:GetPropertyChangedSignal("Position"):Connect(updatePosition)
		updatePosition() -- inferred equivalent call
		frame.Parent = scoreboard
	end)

	updateIcons()
	updatePosition() -- inferred equivalent call
end

local flag2 = false

function ActiveModifierIcons:Show()
	if not flag2 and isInGameplayPlace() then -- inferred equivalent call
		initialize()
		flag2 = true
	end

	if not scope then
		return
	end
	flag = true
	ActiveModifierIcons.IsShowing = true
	updateIcons()
end

function ActiveModifierIcons:Hide()
	flag = false
	if visible then
		visible:set(false)
	end
	ActiveModifierIcons.IsShowing = false
end

return ActiveModifierIcons