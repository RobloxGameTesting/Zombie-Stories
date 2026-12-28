local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Children, OnEvent, peek = Fusion.Children, Fusion.OnEvent, Fusion.peek

local GenericButton = require("./GenericButton")

return function(props)
	local scope = props.scope

	local text = props.Text or "X"
	local font = props.Font or Enum.Font.GothamBold
	local textScaled = props.TextScaled == nil or props.TextScaled
	local textSize = props.TextSize or 14
	local position = props.Position or UDim2.new(0.5, 0, 0.5, 0)
	local size = props.Size or UDim2.new(1, 0, 1, 0)
	local anchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5)
	local textColor3 = props.TextColor3 or Color3.fromRGB(255, 255, 255)
	local textTransparency = props.TextTransparency or 0
	local textWrapped = props.TextWrapped or false
	local textXAlignment = props.TextXAlignment or Enum.TextXAlignment.Center
	local textYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center
	local textTruncate = props.TextTruncate or Enum.TextTruncate.None
	local textStrokeTransparency = props.TextStrokeTransparency or 1
	local textStrokeColor3 = props.TextStrokeColor3 or Color3.fromRGB(0, 0, 0)
	local backgroundTransparency = props.BackgroundTransparency or 1
	local backgroundColor3 = props.BackgroundColor3 or Color3.fromRGB(0, 0, 0)

	return GenericButton({
		scope = scope,
		isHovering = props.isHovering,
		isHeldDown = props.isHeldDown,
		Disabled = props.Disabled,
		OnClick = props.OnClick,
		ButtonSound = props.ButtonSound,
		HoverSound = props.HoverSound,
		OutlineColor3 = props.OutlineColor3,
		OutlineHoverColor3 = props.OutlineHoverColor3,
		OutlineThickness = props.OutlineThickness,
		OutlineEnabled = props.OutlineEnabled,
		RippleColor3 = props.RippleColor3,
		RippleDuration = props.RippleDuration,

		Text = text,
		Font = font,
		TextScaled = textScaled,
		TextSize = textSize,
		Position = position,
		Size = size,
		AnchorPoint = anchorPoint,
		TextColor3 = textColor3,
		TextTransparency = textTransparency,
		TextWrapped = textWrapped,
		TextXAlignment = textXAlignment,
		TextYAlignment = textYAlignment,
		TextTruncate = textTruncate,
		TextStrokeTransparency = textStrokeTransparency,
		TextStrokeColor3 = textStrokeColor3,
		BackgroundTransparency = backgroundTransparency,
		BackgroundColor3 = backgroundColor3,
		Visible = props.Visible,
		UIAspectRatio = 1,
		ZIndex = props.ZIndex or 1,

		Children = { props.Children },
	})
end