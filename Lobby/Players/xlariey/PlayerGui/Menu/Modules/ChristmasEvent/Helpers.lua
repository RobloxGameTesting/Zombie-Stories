local ui = game:GetService("ReplicatedStorage").common.ZS_Framework.UI
local UIKit = require(ui.UIKit)
local Theme = require(ui.Theme)
local Parts = require(script.Parent.Parent.HalloweenEvent.Parts)
local Art = require(script.Parent.Art)
local Theme2 = require(script.Parent.Theme)
local View = require(script.Parent.View)
local Colors = Theme2.Colors

local Helpers = { ImageSlot = Art.ImageSlot }

function Helpers.PriceTag(scope, kind: string, p, options)
	local options2 = options or {}
	local priceStyle = View.PriceStyle(kind, p)
	local icon = priceStyle.Icon or options2.ShortIcon
	local priceTag = UIKit.PriceTag({
		scope = scope,
		Name = options2.Name or kind,
		Position = options2.Position,
		Size = options2.Size,
		Text = options2.Text or priceStyle.Text,
		AnchorPoint = options2.AnchorPoint,
		TextSize = options2.TextSize,
		StrokeColor3 = Colors[priceStyle.Stroke],
		TextColor3 = Colors[priceStyle.Ink],
		BackgroundColor3 = if kind ~= "ZBucks" then Colors.Snow else nil,
		GradientColor = if priceStyle.Icon
			then Theme2.Gradients.Snowflake
			elseif kind ~= "ZBucks" then Theme.Menu.ButtonGradient
			else nil,

		Children = {
			if icon
				then Art.Snowflake(scope, {
					Tint = if options2.ShortIcon then Colors.Short else nil,
					Position = UDim2.new(0, 6, 0.5, -9),
					Size = UDim2.fromOffset(18, 18),
					Height = 18,
					ZIndex = 7,
					SlotLabels = options2.SlotLabels,
				})
				else nil,

			if priceStyle.Bar then Parts.Inset(scope, {
				Name = "Bar",
				Position = UDim2.fromScale(0.25, 0.44),
				Size = UDim2.fromScale(0.5, 0.12),
				BackgroundColor3 = Colors.Grey,
				ZIndex = 7,
			}) else nil,
		},
	})

	priceTag.GradientFill.Visible = kind ~= "Grey"
	if icon then
		priceTag.Label.Position = UDim2.fromOffset(22, 0)
		priceTag.Label.Size = UDim2.new(1, -22, 1, 0)
	end
	return priceTag
end

function Helpers.GateTile(scope, gateState, options)
	local options2 = options or {}
	local gateStyle = View.GateStyle(gateState)
	local side = options2.Side or 72
	local width = options2.Width or side
	return UIKit.Card({
		scope = scope,
		Name = options2.Name or gateState,
		Position = options2.Position,
		Size = UDim2.fromOffset(width, side),
		StrokeColor3 = Colors[gateStyle.Stroke],
		StrokeThickness = 2,
		ClipsDescendants = false,
		Children = {
			Art.ImageSlot(scope, "GateTile", {
				Width = width,
				Height = side,
				GateState = gateState,
				SlotLabels = options2.SlotLabels,
			}),
			scope:New("ImageLabel")({
				Name = "Glyph",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.46, 0.46),
				BackgroundTransparency = 1,
				Image = gateStyle.Image,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 3,
			}),
		},
	})
end

function Helpers.FrostedFrame(scope, p)
	local clone = table.clone(p)
	local clone2 = table.clone(clone.Children or {})
	table.insert(
		clone2,
		Art.ImageSlot(scope, "FrameFrost", {
			Name = "Frost",
			Width = clone.Width,
			SlotLabels = clone.SlotLabels,
			ZIndex = 12,
			TagPosition = UDim2.new(0, 6, 1, -18),
		})
	)

	clone.scope = scope
	clone.Children = clone2
	return UIKit.Card(clone)
end

function Helpers.SectionLabel(p, text, options)
	local options2 = options or {}
	local labelWidth = options2.LabelWidth or 145
	return Parts.Inset(p, {
		Name = "SectionLabel",
		Position = options2.Position,
		Size = options2.Size or UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Children = {
			Parts.Text(p, {
				Text = text,
				Size = UDim2.fromOffset(labelWidth, 28),
				TextSize = options2.TextSize or 18,
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Accent,
				Outline = 1,
			}),
			Art.ImageSlot(p, "SectionDivider", {
				Position = UDim2.new(0, labelWidth + 8, 0.5, -2),
				Size = UDim2.new(1, -labelWidth - 8, 0, 4),
				Width = options2.DividerWidth or 300,
				Height = 4,
				SlotLabels = options2.SlotLabels,
			}),
		},
	})
end

function Helpers.BalancePill(scope, data, text, slotLabels)
	local snowflake = Art.Snowflake(scope, {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(data.PillIcon, data.PillIcon),
		Height = data.PillIcon,
		SlotLabels = slotLabels,
		TagPosition = UDim2.fromOffset(-38, data.PillIcon),
	})
	return Parts.Inset(scope, {
		Name = "SnowflakesBalance",
		Size = UDim2.fromOffset(data.PillW, data.PillH),
		BackgroundColor3 = Colors.Snow,
		Gradient = Theme.Menu.ButtonGradient,
		Corner = data.PillH,
		Children = {
			Parts.Stroke(scope, Colors.Ice, 1),
			Parts.List(scope, { Padding = 6 }),
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, data.PillPadL),
				PaddingRight = UDim.new(0, data.PillPadR),
			}),
			snowflake,
			Parts.Text(scope, {
				Name = "Amount",
				LayoutOrder = 2,
				Text = text,
				Size = UDim2.fromOffset(data.PillW - data.PillPadL - data.PillPadR - data.PillIcon - 6, data.PillH),
				MaxTextSize = data.PillSize,
				TextColor3 = Colors.Snow,
				Outline = 1,
			}),
		},
	}), snowflake
end

function Helpers.PopSlot(scope, p, position, size, p2)
	local uiScale = scope:New("UIScale")({ Name = "Pop" })
	return scope:New("Frame")({
		Name = p .. "Slot",
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		ZIndex = 7,
		[scope.Children] = {
			scope:New("Frame")({
				Name = "Pop",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				[scope.Children] = { uiScale, p2 },
			}),
		},
	}), uiScale
end

return Helpers