local Theme = require(script.Parent.Theme)
local GenericButton = require(script.Parent.Components.GenericButton)
local GenericExitButton = require(script.Parent.Components.GenericExitButton)
local MenuBase = require(script.Parent.Components.MenuBase)
local Panel = require(script.Panel)
local ScrollList = require(script.ScrollList)
local Card = require(script.Card)
local Dropdown = require(script.Dropdown)
local Toggle = require(script.Toggle)
local Slider = require(script.Slider)
local AvatarSlot = require(script.AvatarSlot)
local Modal = require(script.Modal)
local Currency = require(script.Currency)
local PriceTag = require(script.PriceTag)
local ItemTile = require(script.ItemTile)
local CategoryButton = require(script.CategoryButton)
local SectionHeader = require(script.SectionHeader)
local GradientOutline = require(script.GradientOutline)
local UISounds = require(script.UISounds)
local FadeGroup = require(script.FadeGroup)
local ProgressBar = require(script.ProgressBar)
local Badge = require(script.Badge)

local function withDefaults(p, items) -- 2 equivalent calls inferred from this helper
	local clone = table.clone(p)
	for k, item in items do
		if clone[k] == nil then
			clone[k] = item
		end
	end
	return clone
end

local UIKit = {}

UIKit.Theme = Theme

function UIKit.Button(props)
	return GenericButton(withDefaults(props, { -- inferred equivalent call
		Font = Theme.Fonts.Button,
		TextColor3 = Theme.Colors.TextPrimary,
		TextSize = Theme.FontSizes.Medium,
		ButtonSound = UISounds.ClickSound,
		HoverSound = UISounds.HoverSound,
	}))
end

function UIKit.CloseButton(props)
	local clone = withDefaults(props, { -- inferred equivalent call
		Font = Theme.Menu.Fonts.Button,
		Text = "X",
		TextScaled = false,
		TextSize = 20,
		TextColor3 = Theme.Colors.CloseButtonText,
		BackgroundTransparency = 0,
		OutlineEnabled = true,
		OutlineColor3 = Theme.Menu.ActionStyles.Danger.Border,
		OutlineThickness = 2,
		ButtonSound = UISounds.CloseSound,
		HoverSound = UISounds.HoverSound,
	})
	local text = clone.Text
	local font = clone.Font
	local textScaled = clone.TextScaled
	local textSize = clone.TextSize
	local textColor3 = clone.TextColor3
	local textStrokeTransparency = clone.TextStrokeTransparency
	local textStrokeColor3 = clone.TextStrokeColor3
	clone.Text = ""
	clone.Children = {
		props.scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
		props.scope:New("UIGradient")({
			Color = Theme.Menu.ActionStyles.Danger.Gradient,
			Rotation = 90,
		}),
		props.scope:New("TextLabel")({
			Name = "CloseGlyph",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = text,
			Font = font,
			TextScaled = textScaled,
			TextSize = textSize,
			TextColor3 = textColor3,
			TextStrokeTransparency = textStrokeTransparency,
			TextStrokeColor3 = textStrokeColor3,
			ZIndex = (props.ZIndex or 1) + 2,
		}),
		props.Children,
	}
	clone.BackgroundColor3 = if props.BackgroundColor3 == nil then Color3.new(1, 1, 1) else props.BackgroundColor3
	return GenericExitButton(clone)
end

function UIKit.Window(p)
	return MenuBase(p)
end

UIKit.Panel = Panel

UIKit.ScrollList = ScrollList
UIKit.Card = Card
UIKit.Dropdown = Dropdown
UIKit.Toggle = Toggle
UIKit.Slider = Slider
UIKit.AvatarSlot = AvatarSlot
UIKit.Modal = Modal
UIKit.Currency = Currency
UIKit.PriceTag = PriceTag
UIKit.ItemTile = ItemTile
UIKit.CategoryButton = CategoryButton
UIKit.SectionHeader = SectionHeader
UIKit.GradientOutline = GradientOutline
UIKit.UISounds = UISounds
UIKit.FadeGroup = FadeGroup
UIKit.ProgressBar = ProgressBar
UIKit.Badge = Badge

UIKit.MenuAction = require(script.MenuAction)

return UIKit