local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local ItemData = require(ReplicatedStorage.common.ItemData)
local Package = script.Parent.Parent
local Parts = require(Package.Parent.HalloweenEvent.Parts)
local Art = require(Package.Parent.HalloweenEvent.Art)
local PackageArt = require(Package.Art)
local PrizeArt = require(Package.PrizeArt)
local RollController = require(Package.RollController)
local RollView = require(Package.RollView)
local Colors = require(Package.Theme).Colors
local peek = Fusion.peek
local Roll = {}

local config = {
	Desktop = {
		Columns = 9,
		TileH = 171,
		Cell = 10,
		Name = 14,
		Odds = 18,
		Check = 72,
		Button = Vector2.new(480, 80),
		Text = 38,
		Gap = 12,
		Bar = Vector2.new(720, 30),
		BarGap = 4,
		BarText = 18,
	},
	Phone = {
		Columns = 7,
		TileH = 98,
		Cell = 7,
		Name = 11,
		Odds = 13,
		Check = 34,
		Button = Vector2.new(300, 54),
		Text = 24,
		Gap = 6,
		Bar = Vector2.new(460, 18),
		BarGap = 4,
		BarText = 12,
	},
}

local function tile(scope, props, data, p, layoutOrder)
	local describe = RollController.Describe(p)
	local state = scope:Computed(function(use)
		return RollView.TileOdds(p, use(props.RollControl.Odds), props.RollControl.Roll.Total)
	end)
	local hoverTooltip = Parts.HoverTooltip(scope, props, describe.ItemId)
	local value = scope:Value(false)
	local yOffset = data.Name * 2 + 4
	local function hover(p)
		if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
			value:set(p)
			if hoverTooltip then
				hoverTooltip(p)
			end
		end
	end
	local card = UIKit.Card({
		scope = scope,
		Name = "Prize_" .. describe.Key,
		AnchorPoint = Parts.Centred.AnchorPoint,
		Position = Parts.Centred.Position,
		Size = Parts.Centred.Size,
		BackgroundColor3 = if describe.ZBucks then Color3.fromRGB(24, 58, 38) else describe.Colors.Back,
		StrokeThickness = 2,
		ClipsDescendants = true,
		StrokeColor3 = scope:Computed(function(use)
			if use(value) or use(props.Selected) == describe.Key then
				return Theme.Menu.AccentCyan
			elseif describe.ZBucks then
				return Colors.ZStroke
			end
			return describe.Colors.Main
		end),
		HoverScale = 1.035,
		OnHoverChanged = hover,
		OnClick = function()
			if not hoverTooltip or UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
				return
			end
			local flag = peek(props.Selected) == describe.Key
			for k in props.TooltipClosers do
				k()
			end
			props.Selected:set(if flag then nil else describe.Key)
			if not flag then
				hoverTooltip(true, true)
			end
		end,
		Children = {
			PrizeArt(scope, props, describe, {
				Position = UDim2.fromOffset(4, data.Odds + 10),
				Size = UDim2.new(1, -8, 1, -(data.Odds + 14 + (describe.ZBucks and 0 or yOffset))),
			}),
			Parts.Text(scope, {
				Name = "Odds",
				Position = UDim2.fromOffset(7, 4),
				Size = UDim2.new(1, -14, 0, data.Odds + 4),
				Text = scope:Computed(function(use)
					return use(state).Text
				end),
				TextColor3 = scope:Computed(function(use)
					return if use(state).Boosted then Colors.Gold else Colors.Snow
				end),
				MaxTextSize = data.Odds,
				Outline = 2,
				ZIndex = 8,
			}),
			if describe.ZBucks
				then nil
				else scope:New("TextLabel")({
					Name = "ItemName",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 5, 1, -4),
					Size = UDim2.new(1, -10, 0, yOffset),
					BackgroundTransparency = 1,
					Text = string.upper(describe.Name),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = describe.Colors.Main,
					TextScaled = true,
					TextWrapped = true,
					TextYAlignment = Enum.TextYAlignment.Bottom,
					ZIndex = 6,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({ MaxTextSize = data.Name, MinTextSize = 8 }),
						scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1.5 }),
					},
				}),
			if describe.CharmName then scope:New("Frame")({
				Name = "Owned",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
				Visible = scope:Computed(function(use)
					return use(state).Owned
				end),
				ZIndex = 7,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					Art.Check(scope, {
						Name = "Check",
						Plain = true,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, (data.Odds + 4 - yOffset) / 2),
						Size = UDim2.fromOffset(data.Check, data.Check),
						ZIndex = 8,
					}),
				},
			}) else nil,
		},
	})

	if props.Debug then
		props.Debug.Register("Prize", describe.Key, {
			Read = function()
				return {
					Name = describe.Name,
					Odds = peek(state).Text,
					Owned = peek(state).Owned,
					Size = card.AbsoluteSize,
				}
			end,
		})
	end
	return Parts.HoverCell(scope, { Name = "Cell_" .. describe.Key, LayoutOrder = layoutOrder, Card = card })
end

local function actions(scope, data, data2)
	local rollControl = data.RollControl
	local computed = scope:Computed(function(use)
		return use(rollControl.Button).State
	end)
	local visible = scope:Computed(function(use): boolean
		local result = use(computed)
		return result == "Ready" or result == "Short"
	end)
	local scopeVisible = scope:Computed(function(use)
		return use(computed) == "Short"
	end)
	local function label(name, layoutOrder, text, textColor)
		return Parts.Text(scope, {
			Name = name,
			LayoutOrder = layoutOrder,
			Text = text,
			TextSize = data2.Text,
			Size = UDim2.fromOffset(0, data2.Button.Y),
			AutomaticSize = Enum.AutomaticSize.X,
			TextColor3 = textColor,
			Outline = 2,
			ZIndex = 9,
		})
	end
	if data.Debug then
		data.Debug.Register("Roll", "Button", {
			Press = rollControl.Press,
			Read = function()
				return peek(rollControl.Button)
			end,
		})
	end
	return scope:New("Frame")({
		Name = "Actions",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -3),
		Size = UDim2.new(1, 0, 0, data2.Button.Y),
		BackgroundTransparency = 1,
		ZIndex = 8,
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 14),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			UIKit.MenuAction({
				scope = scope,
				Name = "RollButton",
				LayoutOrder = 1,
				Size = UDim2.fromOffset(data2.Button.X, data2.Button.Y),
				ZIndex = 8,
				TextSize = data2.Text,
				Text = scope:Computed(function(use)
					return use(visible) and "" or use(rollControl.Button).Text
				end),
				Style = scope:Computed(function(use)
					return use(computed) == "Ready" and "Positive" or "Neutral"
				end),
				Enabled = scope:Computed(function(use)
					return use(computed) == "Ready"
				end),
				OnClick = rollControl.Press,
				Children = {
					scope:New("Frame")({
						Name = "Price",
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Visible = visible,
						ZIndex = 9,
						[scope.Children] = {
							scope:New("UIListLayout")({
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								Padding = UDim.new(0, data2.Text / 3),
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							label("Verb", 1, "ROLL", Colors.Snow),
							PackageArt.Snowflake(scope, {
								LayoutOrder = 2,
								Size = UDim2.fromOffset(data2.Text, data2.Text),
								Height = data2.Text,
								SlotLabels = data.SlotLabels,
								ZIndex = 9,
							}),
							label(
								"Cost",
								3,
								tostring(rollControl.Roll.Cost),
								scope:Computed(function(use)
									return if use(scopeVisible) then Colors.Short else Colors.Snow
								end)
							),
						},
					}),
				},
			}),
			UIKit.MenuAction({
				scope = scope,
				Name = "EarnButton",
				LayoutOrder = 2,
				Size = UDim2.fromOffset(data2.Button.X, data2.Button.Y),
				ZIndex = 8,
				Visible = scopeVisible,
				TextSize = data2.Text * 0.75,
				Text = "EARN SNOWFLAKES",
				Style = "Positive",
				OnClick = function()
					data.SelectTab("Challenges")
				end,
			}),
		},
	})
end

local function guaranteeBar(scope, data, data2)
	local rollControl = data.RollControl
	return scope:New("Frame")({
		Name = "Guarantee",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -(data2.Button.Y + data2.Gap + 3)),
		Size = UDim2.fromOffset(data2.Bar.X, data2.Bar.Y),
		BackgroundTransparency = 1,
		Visible = data.Loaded,
		ZIndex = 8,
		[scope.Children] = {
			Parts.Bar(scope, {
				Size = UDim2.fromScale(1, 1),
				Fraction = scope:Computed(function(use)
					return use(rollControl.Dry) / (rollControl.Roll.Guarantee - 1)
				end),
				FillColor3 = ItemData.RarityColors.Exclusive.Main,
				Text = rollControl.GuaranteeText,
				TextSize = data2.BarText,
				ZIndex = 8,
			}),
		},
	})
end

function Roll.Build(scope, data)
	local dims, rollControl = data.Dims, data.RollControl
	local data2 = if data.Compact then config.Phone else config.Desktop
	local columns = data2.Columns
	local xOffset = math.floor((dims.PageW - 24 - (columns - 1) * data2.Cell) / columns)
	local list = {}

	for k, v in rollControl.Roll.Odds(0) do
		table.insert(list, tile(scope, data, data2, v, k))
	end
	local rounded = math.ceil(#list / columns)
	return {
		UIKit.ScrollList({
			scope = scope,
			Name = "Prizes",
			Size = UDim2.fromOffset(
				dims.PageW,
				dims.PageH - data2.Button.Y - data2.Gap - 3 - data2.Bar.Y - data2.BarGap
			),
			ContentPadding = 6,
			CanvasPadding = 0,
			Scale = data.Scale,
			ScrollBarThickness = dims.ScrollW,
			ZIndex = 2,
			Children = {
				scope:New("Frame")({
					Name = "Grid",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, rounded * data2.TileH + (rounded - 1) * data2.Cell),
					[scope.Children] = {
						scope:New("UIGridLayout")({
							CellSize = UDim2.fromOffset(xOffset, data2.TileH),
							CellPadding = UDim2.fromOffset(data2.Cell, data2.Cell),
							FillDirectionMaxCells = columns,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						list,
					},
				}),
			},
		}),
		guaranteeBar(scope, data, data2),
		actions(scope, data, data2),
	}
end

return Roll