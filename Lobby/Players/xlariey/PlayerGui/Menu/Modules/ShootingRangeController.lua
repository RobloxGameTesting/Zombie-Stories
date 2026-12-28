local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local ShootingRangeConfig = require(script.Parent.ShootingRangeConfig)

local ShootingRangeController = {}

local flag = false
local scope
local v = {}

local state
local scopeState
local state2
local value
local text
local value2
local value3
local value4
local scopeText

local guiObject
local mountedSurface

local function formatTime(seconds: number?): string
	if seconds == nil then
		return "--:--.--"
	end

	local clamped = math.max(0, seconds)
	local minutes = math.floor(clamped / 60)
	local seconds2 = math.floor(clamped % 60)
	local rounded = math.floor((clamped - math.floor(clamped)) * 100)
	return string.format("%02d:%02d.%02d", minutes, seconds2, rounded)
end

local function getSettings()
	return {
		TopEnabled = Fusion.peek(state),
		BottomEnabled = Fusion.peek(scopeState),
		TargetCount = Fusion.peek(state2),
	}
end

local function notifySettingsChanged() -- 3 equivalent calls inferred from this helper
	if v.OnSettingsChanged then
		v.OnSettingsChanged(getSettings())
	end
end

local function sectionLabel(className: string, layoutOrder: number)
	return scope:New("TextLabel")({
		Name = className,
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Text = className,
		Font = Theme.Menu.Fonts.Header,
		TextColor3 = Theme.Menu.AccentCyan,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		[scope.Children] = {
			scope:New("UITextSizeConstraint")({ MaxTextSize = 16 }),
		},
	})
end

local function buildPresetRow()
	local categoryButtons = {}
	local clone = table.clone(ShootingRangeConfig.TargetCountPresets)
	table.sort(clone)
	for layoutOrder, text2 in ipairs(clone) do
		table.insert(
			categoryButtons,
			UIKit.CategoryButton({
				scope = scope,
				Name = "TargetCount" .. text2,
				Size = UDim2.new(1 / 3, -6, 1, 0),
				LayoutOrder = layoutOrder,
				Text = tostring(text2),
				Selected = scope:Computed(function(use)
					return use(state2) == text2
				end),
				Disabled = scope:Computed(function(use)
					return use(text) == "RUNNING"
				end),
				OnClick = function()
					state2:set(text2)
					notifySettingsChanged() -- inferred equivalent call
				end,
			})
		)
	end

	return scope:New("Frame")({
		Name = "TargetCountPresets",
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
		LayoutOrder = 5,
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}),
			categoryButtons,
		},
	})
end

local function buildConfigPanel()
	local scrollingFrame = scope:New("ScrollingFrame")({
		Name = "Content",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -24, 1, -24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarImageColor3 = Theme.Menu.Accent,
		ScrollBarThickness = 4,
		ScrollingEnabled = true,
		ClipsDescendants = true,
		[scope.Children] = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 14),
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 12),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 14),
			}),
			sectionLabel("TARGET LANES", 1),
			UIKit.Toggle({
				scope = scope,
				Name = "TopTargets",
				LayoutOrder = 2,
				Text = "TOP TARGETS",
				Description = "Airborne targets",
				Value = state,
				Visible = scope:Computed(function(use)
					return use(text) ~= "RUNNING"
				end),
				OnChanged = notifySettingsChanged,
			}),
			UIKit.Toggle({
				scope = scope,
				Name = "BottomTargets",
				LayoutOrder = 3,
				Text = "BOTTOM TARGETS",
				Description = "Ground targets",
				Value = scopeState,
				Visible = scope:Computed(function(use)
					return use(text) ~= "RUNNING"
				end),
				OnChanged = notifySettingsChanged,
			}),
			buildPresetRow(),
			UIKit.Button({
				scope = scope,
				Name = "ResetDefaults",
				Size = UDim2.new(1, 0, 0, 34),
				LayoutOrder = 7,
				Text = "RESET DEFAULTS",
				Font = Theme.Menu.Fonts.Button,
				TextScaled = true,
				TextColor3 = Theme.Menu.Text,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.8,
				TextStrokeTransparency = 0.5,
				TextStrokeColor3 = Theme.Menu.HeaderStroke,
				Children = {
					scope:New("UICorner")({ CornerRadius = Theme.Menu.CornerScale }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Theme.Menu.BorderUnselected,
						Thickness = Theme.Menu.StrokeThickness,
					}),
				},
				Disabled = scope:Computed(function(use)
					return use(text) == "RUNNING"
				end),
				OnClick = function()
					ShootingRangeController:ResetDefaults()
					if v.OnReset then
						v.OnReset()
					end
				end,
			}),
		},
	})

	return UIKit.Card({
		scope = scope,
		Name = "Configuration",
		Size = UDim2.new(0.58, -18, 1, -86),
		Position = UDim2.new(0, 12, 0, 74),
		BackgroundColor3 = Theme.Menu.PanelDeep,
		Children = { scrollingFrame },
	})
end

local function buildStatusPanel()
	local scrollingFrame = scope:New("ScrollingFrame")({
		Name = "Content",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -24, 1, -24),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarImageColor3 = Theme.Menu.Accent,
		ScrollBarThickness = 4,
		ScrollingEnabled = true,
		ClipsDescendants = true,
		[scope.Children] = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 4),
				PaddingBottom = UDim.new(0, 10),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 10),
			}),
			scope:New("TextLabel")({
				Name = "State",
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Text = text,
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = scope:Computed(function(use)
					return if use(text) == "COMPLETE" then Theme.Menu.Positive else Theme.Menu.Accent
				end),
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Center,
			}),
			scope:New("TextLabel")({
				Name = "Timer",
				Size = UDim2.new(1, 0, 0, 78),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Text = scope:Computed(function(use)
					return formatTime(use(value2))
				end),
				Font = Enum.Font.Code,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 48 }),
				},
			}),
			scope:New("TextLabel")({
				Name = "Remaining",
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				LayoutOrder = 3,
				Text = scope:Computed(function(use): string
					if use(text) == "READY" then
						return "USE RANGE PROMPT TO START"
					elseif use(text) == "COMPLETE" then
						return "ALL TARGETS CLEARED"
					elseif use(text) == "STOPPED" then
						return "ROUND STOPPED"
					end
					return string.format("TARGETS LEFT  •  %d", use(value3))
				end),
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Center,
			}),
			scope:New("Frame")({
				Name = "Divider",
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = Theme.Menu.Border,
				BorderSizePixel = 0,
				LayoutOrder = 4,
			}),
			scope:New("TextLabel")({
				Name = "Best",
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundTransparency = 1,
				LayoutOrder = 5,
				Text = scope:Computed(function(use)
					return string.format("BEST  •  %s", formatTime(use(value4)))
				end),
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = Theme.Menu.Positive,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({
						MinTextSize = 8,
						MaxTextSize = 18,
					}),
				},
			}),
			scope:New("TextLabel")({
				Name = "Setup",
				Size = UDim2.new(1, 0, 0, 54),
				BackgroundTransparency = 1,
				LayoutOrder = 6,
				Text = scopeText,
				Font = Enum.Font.Code,
				TextColor3 = Theme.Menu.TextMuted,
				TextScaled = true,
				TextWrapped = true,
				TextTruncate = Enum.TextTruncate.None,
				TextXAlignment = Enum.TextXAlignment.Center,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({
						MinTextSize = 6,
						MaxTextSize = 12,
					}),
				},
			}),
		},
	})

	return UIKit.Card({
		scope = scope,
		Name = "Status",
		Size = UDim2.new(0.42, -18, 1, -86),
		Position = UDim2.new(0.58, 6, 0, 74),
		BackgroundColor3 = Theme.Menu.PanelInset,
		Children = { scrollingFrame },
	})
end

function ShootingRangeController:Init(options)
	if flag then
		v = options or v
		return
	end

	flag = true
	v = options or {}
	scope = Fusion.scoped(Fusion, fusion_utils)

	local defaults = ShootingRangeConfig.CloneDefaults()
	state = scope:Value(defaults.TopEnabled)
	scopeState = scope:Value(defaults.BottomEnabled)
	state2 = scope:Value(defaults.TargetCount)
	value = scope:Value(0)
	text = scope:Value("READY")
	value2 = scope:Value(0)
	value3 = scope:Value(0)
	value4 = scope:Value(nil)
	scopeText = scope:Value("TOP TARGETS: ON | BOTTOM TARGETS: ON | 10 TARGETS TOTAL")

	local textLabel = scope:New("TextLabel")({
		Name = "Header",
		Size = UDim2.new(1, -24, 0, 52),
		Position = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Text = "SHOOTING RANGE",
		Font = Theme.Menu.Fonts.Title,
		TextColor3 = Theme.Menu.Text,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		[scope.Children] = {
			scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 2 }),
			scope:New("UITextSizeConstraint")({ MaxTextSize = 28 }),
		},
	})

	guiObject = UIKit.Card({
		scope = scope,
		Name = "ShootingRangePanel",
		Parent = nil,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundColor3 = Theme.Menu.PanelDeep,
		Shade = false,
		Children = {
			textLabel,
			scope:New("Frame")({
				Name = "AccentLine",
				Size = UDim2.new(1, -24, 0, 2),
				Position = UDim2.new(0, 12, 0, 64),
				BackgroundColor3 = Theme.Menu.Accent,
				BorderSizePixel = 0,
			}),
			buildConfigPanel(),
			buildStatusPanel(),
		},
	})
end

function ShootingRangeController:GetSettings()
	return getSettings()
end

function ShootingRangeController:SetSettings(settings)
	local result = ShootingRangeConfig.Sanitize(settings)
	state:set(result.TopEnabled)
	scopeState:set(result.BottomEnabled)
	state2:set(result.TargetCount)
	notifySettingsChanged() -- inferred equivalent call
end

function ShootingRangeController:ResetDefaults()
	local defaults = ShootingRangeConfig.CloneDefaults()
	state:set(defaults.TopEnabled)
	scopeState:set(defaults.BottomEnabled)
	state2:set(defaults.TargetCount)
	notifySettingsChanged() -- inferred equivalent call
end

function ShootingRangeController:SetAvailableTargets(availableTargets: number)
	value:set(math.max(0, math.floor(availableTargets)))
end

function ShootingRangeController:SetSetupText(setupText: string)
	scopeText:set(setupText)
end

function ShootingRangeController:SetRoundState(p: string, p2: number, value: number, p3: number?)
	text:set(p)
	value2:set(math.max(0, p2))
	value3:set(math.max(0, math.floor(value)))
	value4:set(p3)
end

function ShootingRangeController:SetBestTime(bestTime: number?)
	value4:set(bestTime)
end

function ShootingRangeController:SetElapsed(p: number, p2: number)
	value2:set(math.max(0, p))
	value3:set(math.max(0, math.floor(p2)))
end

function ShootingRangeController:MountToSurface(parent): boolean
	if not flag or not guiObject or not parent then
		return false
	end

	mountedSurface = parent
	guiObject.Parent = parent
	guiObject.AnchorPoint = Vector2.new(0, 0)
	guiObject.Position = UDim2.fromScale(0, 0)
	guiObject.Size = UDim2.fromScale(1, 1)
	local setup = guiObject:FindFirstChild("Setup", true)
	if setup and setup:IsA("TextLabel") then
		setup.TextWrapped = true
		setup.TextTruncate = Enum.TextTruncate.None
	end
	return true
end

function ShootingRangeController:Detach()
	if guiObject then
		guiObject.Parent = nil
	end
	mountedSurface = nil
end

function ShootingRangeController:GetMountedSurface()
	return mountedSurface
end

return ShootingRangeController