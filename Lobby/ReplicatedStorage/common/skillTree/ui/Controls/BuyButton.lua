local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local ButtonFeedback = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.ButtonFeedback)

local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local peek = Fusion.peek

return function(props)
	local scope = props.scope
	local play = Theme.Menu.NavigationColors.Play
	local state = scope:Computed(function(use)
		return props.Enabled == nil or use(props.Enabled)
	end)
	local value = scope:Value(false)
	local backgroundColor = scope:Computed(function(use)
		return if use(state) then play.Fill else Color3.fromRGB(64, 70, 76)
	end)
	local color = scope:Computed(function(use)
		return if use(state) then play.Accent else Theme.Menu.Border
	end)
	local scopeColor = scope:Computed(function(use): ColorSequence
		if not use(state) then
			return ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(64, 70, 76)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 42, 47)),
			})
		end

		local value2 = play.Gradient.Keypoints[1].Value
		local value3 = play.Gradient.Keypoints[#play.Gradient.Keypoints].Value
		if use(value) then
			value2 = value2:Lerp(Color3.new(1, 1, 1), 0.08)
			value3 = value3:Lerp(Color3.new(1, 1, 1), 0.05)
		end
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, value2),
			ColorSequenceKeypoint.new(1, value3),
		})
	end)
	local textColor = scope:Computed(function(use)
		return if use(state) then Theme.Menu.Text else Theme.Menu.TextMuted
	end)
	local textTransparency = scope:Computed(function(use)
		return if use(state) then 0 else 0.35
	end)
	local textButton

	textButton = scope:New("TextButton")({
		Name = "Buy",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = 0,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(3, 1),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Text = "",

		[OnEvent("Activated")] = function()
			if peek(state) and props.OnClick then
				UIKit.UISounds.ClickSound:Play()
				props.OnClick()
			end
		end,
		[OnEvent("MouseEnter")] = function()
			if peek(state) then
				value:set(true)
				UIKit.UISounds.HoverSound:Play()
			end
		end,
		[OnEvent("MouseLeave")] = function()
			value:set(false)
		end,
		[OnEvent("MouseButton1Down")] = function(a, b)
			if peek(state) then
				ButtonFeedback.Ripple(textButton, ButtonFeedback.PointFromMouseEvent(a, b), play.Accent)
			end
		end,

		[Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
			scope:New("UIGradient")({
				Color = scopeColor,
				Rotation = Theme.Menu.ShadeRotation,
			}),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = color,
				Thickness = Theme.Stroke.Thin,
			}),
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 2.93 }),
			scope:New("UISizeConstraint")({ MinSize = Vector2.new(120, 41) }),
			scope:New("TextLabel")({
				Name = "Label",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "BUY",
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = textColor,
				TextTransparency = textTransparency,
				TextScaled = true,
				ZIndex = 1,
			}),
		},
	})
	return textButton
end