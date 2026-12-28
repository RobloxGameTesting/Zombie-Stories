local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local useSleepingSpring = require(ReplicatedStorage.common.fusion_utils).useSleepingSpring
local OnEvent = Fusion.OnEvent
local ModifierData = require(ReplicatedStorage.common.ZS_Shared.Data.ModifierData)
local ModifierTooltip = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierTooltip)
local ModifierUtil = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierUtil)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local ButtonFeedback = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.ButtonFeedback)
local UISounds = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.UISounds)

local ModifierSelect = {}

local function isTouchOnly() -- 4 equivalent calls inferred from this helper
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function humanizeGrouping(grouping: string): (string, number) -- 2 equivalent calls inferred from this helper
	return grouping:gsub("([a-z])([A-Z])", "%1 %2")
end

local function orderedGroups()
	local valuesByKey = {}
	for k, modifierData in ModifierData do
		local grouping = modifierData.Grouping
		if grouping and ModifierUtil.IsAvailable(k) then
			valuesByKey[grouping] = valuesByKey[grouping] or {}
			table.insert(valuesByKey[grouping], k)
		end
	end

	local result = {}
	for grouping, list in valuesByKey do
		table.sort(list, function(a, b): boolean
			local zBucksMultiplier = ModifierData[a].ZBucksMultiplier or 0
			local zBucksMultiplier2 = ModifierData[b].ZBucksMultiplier or 0
			if zBucksMultiplier == zBucksMultiplier2 then
				return a < b
			end
			return zBucksMultiplier > zBucksMultiplier2
		end)
		table.insert(result, { grouping = grouping, ids = list })
	end
	table.sort(result, function(a, b)
		return humanizeGrouping(a.grouping) < humanizeGrouping(b.grouping) -- inferred equivalent call
	end)
	return result
end

function ModifierSelect.Tile(props)
	local scope = props.scope
	local id = props.Id
	local modifierData = ModifierData[id]
	if not modifierData then
		return scope:New("Frame")({ Name = "MissingModifier", Visible = false })
	end

	local interactive = props.Interactive ~= false
	local size = props.Size or UDim2.fromOffset(if isTouchOnly() then 46 else 56, if isTouchOnly() then 46 else 56) -- inferred equivalent call
	local v = if type(props.Selected) == "boolean" or props.Selected == nil
		then scope:Value(props.Selected == true)
		else props.Selected
	local v2 = if type(props.Dimmed) == "boolean" or props.Dimmed == nil
		then scope:Value(props.Dimmed == true)
		else props.Dimmed
	local value = scope:Value(false)
	local scale = useSleepingSpring(
		scope,
		scope:Computed(function(use)
			return if interactive and use(value) then 1.05 else 1
		end),
		28,
		1
	)
	local v3
	local props2 = {
		Name = id,
		Size = size,
		LayoutOrder = props.LayoutOrder or 0,
		BackgroundColor3 = Theme.Menu.PanelInset,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Image = ModifierUtil.GetModifierIcon(id) or "",
		ImageColor3 = scope:Computed(function(use)
			return if use(v2) then Color3.fromRGB(120, 120, 120) else Color3.fromRGB(255, 255, 255)
		end),
		ScaleType = Enum.ScaleType.Fit,

		Active = true,
		[scope.Children] = {
			scope:New("UIScale")({ Scale = scale }),
			scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = scope:Computed(function(use)
					return if use(v) then Theme.Menu.AccentCyan else Theme.Menu.AccentSoft
				end),
				Thickness = 2,
				Enabled = scope:Computed(function(use)
					return interactive and (use(v) or use(value))
				end),
				Transparency = scope:Computed(function(use): number
					if use(v2) then
						return 0.65
					end
					return if use(v) then 0 else 0.25
				end),
			}),
			scope:New("TextLabel")({
				Name = "StatText",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.new(1, -2, 0, 18),
				BackgroundTransparency = 1,
				Text = ModifierUtil.GetModifierStatText(id),
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = scope:Computed(function(use)
					return if use(v2) then Color3.fromRGB(150, 150, 150) else Theme.Menu.Text
				end),
				TextScaled = true,
				ZIndex = 2,
				[scope.Children] = {
					scope:New("UITextSizeConstraint")({ MaxTextSize = 14 }),
					scope:New("UIStroke")({ Color = Color3.new(0, 0, 0), Thickness = 2 }),
				},
			}),
		},
	}

	if interactive then
		props2.AutoButtonColor = false
		props2[OnEvent("MouseEnter")] = function()
			value:set(true)
			UISounds.Hover()
			if props.OnHover then
				props.OnHover(id)
			end
		end
		props2[OnEvent("MouseLeave")] = function()
			value:set(false)
			if props.OnHover then
				props.OnHover(nil)
			end
		end
		props2[OnEvent("MouseButton1Down")] = function(a, b)
			if v3 then
				ButtonFeedback.Ripple(v3, ButtonFeedback.PointFromMouseEvent(a, b), Theme.Menu.AccentCyan)
			end
		end
		props2[OnEvent("Activated")] = function()
			UISounds.Click()
			if props.OnHover then
				props.OnHover(id)
			end
			if props.OnClick then
				props.OnClick(id)
			end
		end
		v3 = scope:New("ImageButton")(props2)
	else
		v3 = scope:New("ImageLabel")(props2)
	end

	ModifierTooltip.bindHover(v3, function()
		return modifierData
	end)
	return v3
end

function ModifierSelect.Section(props)
	local scope = props.scope
	local selection = props.Selection
	local result = orderedGroups()
	local frames = {}

	for i, item in ipairs(result) do
		local tiles = {}
		for layoutOrder, id in ipairs(item.ids) do
			local modifier = selection.ModifierList[id]
			local isActive = modifier.IsActive
			local dimmed = scope:Computed(function(use)
				return selection.IsGroupActive(item.grouping, use) and not use(isActive)
			end)
			table.insert(
				tiles,
				ModifierSelect.Tile({
					scope = scope,
					Id = id,
					LayoutOrder = layoutOrder,
					Selected = isActive,
					Dimmed = dimmed,
					OnClick = selection.ToggleModifier,
					OnHover = props.OnHover,
				})
			)
		end

		table.insert(
			frames,
			scope:New("Frame")({
				Name = item.grouping,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = i + 1,
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 3),
					}),
					scope:New("TextLabel")({
						Size = UDim2.new(1, 0, 0, 18),
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Text = string.upper(humanizeGrouping(item.grouping)),
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.TextMuted,
						TextSize = 16,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
					scope:New("Frame")({
						Name = "Tiles",
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						LayoutOrder = 2,
						BackgroundTransparency = 1,
						[scope.Children] = {
							scope:New("UIGridLayout")({
								CellSize = UDim2.fromOffset(
									if isTouchOnly() then 46 else 56, -- inferred equivalent call
									if isTouchOnly() then 46 else 56 -- inferred equivalent call
								),

								CellPadding = UDim2.fromOffset(6, 6),
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							tiles,
						},
					}),
				},
			})
		)
	end

	local frame = scope:New("Frame")({
		Name = "Body",
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Menu.Panel,
		BackgroundTransparency = 0.03,
		BorderSizePixel = 0,
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Theme.Menu.AccentCyan,
				Thickness = 1,
				Transparency = 0.45,
			}),
			scope:New("UIPadding")({
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
			}),
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}),
			scope:New("Frame")({
				Name = "Header",
				Size = UDim2.new(1, 0, 0, 22),
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("TextLabel")({
						Size = UDim2.new(1, -54, 1, 0),
						BackgroundTransparency = 1,
						Text = "STORY MODIFIERS",
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.Text,
						TextSize = 14,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
					scope:New("TextButton")({
						Name = "Clear",
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.fromScale(1, 0),
						Size = UDim2.fromOffset(50, 22),
						BackgroundTransparency = 1,
						Text = "CLEAR",
						Font = Theme.Menu.Fonts.Button,
						TextColor3 = Theme.Menu.AccentCyan,
						TextSize = 11,
						[OnEvent("Activated")] = selection.Clear,
					}),
				},
			}),
			frames,
		},
	})

	return scope:New("Frame")({
		Name = "ModifierSection",

		Size = UDim2.new(1, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.LayoutOrder or 7,
		Visible = props.Visible == nil or props.Visible,
		BackgroundTransparency = 1,
		[scope.Children] = {
			frame,
			scope:New("TextButton")({
				Name = "DisabledOverlay",
				Size = UDim2.fromScale(1, 1),
				ZIndex = 10,
				AutoButtonColor = false,
				Active = true,
				Visible = props.Disabled or false,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				Text = "Modifiers Disabled",
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.TextMuted,
				TextSize = 18,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				},
			}),
		},
	})
end

function ModifierSelect.Row(props)
	local scope = props.scope
	return scope:New("Frame")({
		Name = props.Name or "Modifiers",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.LayoutOrder or 0,
		Visible = scope:Computed(function(use)
			return (props.Enabled == nil or props.Enabled) and #use(props.Modifiers) > 0
		end),
		BackgroundTransparency = 1,
		[scope.Children] = {
			scope:New("TextLabel")({
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				Text = "MODIFIERS",
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.TextMuted,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			scope:New("Frame")({
				Name = "Tiles",
				Position = UDim2.fromOffset(0, 16),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				[scope.Children] = {
					scope:New("UIGridLayout")({
						CellSize = UDim2.fromOffset(36, 36),
						CellPadding = UDim2.fromOffset(5, 5),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					scope:ForPairs(props.Modifiers, function(_, scope, layoutOrder, id)
						return layoutOrder, ModifierSelect.Tile({
							scope = scope,
							Id = id,
							Interactive = false,
							LayoutOrder = layoutOrder,
							Size = UDim2.fromOffset(36, 36),
						})
					end),
				},
			}),
		},
	})
end

return ModifierSelect