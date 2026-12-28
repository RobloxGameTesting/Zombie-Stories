local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Children, OnEvent, peek = Fusion.Children, Fusion.OnEvent, Fusion.peek
local ButtonFeedback = require(script.Parent.Parent.UIKit.ButtonFeedback)

return function(props)
	local scope = props.scope

	local disabled = props.Disabled or scope:Value(false)
	local isHovering = props.isHovering or scope:Value(false)
	local isHeldDown = props.isHeldDown or scope:Value(false)

	local text = props.Text or ""
	local font = props.Font or Enum.Font.SourceSans
	local textScaled = props.TextScaled or false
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
	local layoutOrder = props.LayoutOrder or 0
	local outlineEnabled = props.OutlineEnabled or false
	local outlineColor3 = props.OutlineColor3 or Color3.fromRGB(70, 96, 122)
	local outlineHoverColor3 = props.OutlineHoverColor3 or outlineColor3
	local outlineThickness = props.OutlineThickness or 2

	local transparency = scope:Computed(function(use): number
		if not use(outlineEnabled) then
			return 1
		end
		return 0.12
	end)

	local backgroundColor = scope:Computed(function(use)
		local currentBackgroundColor3 = use(backgroundColor3)

		if use(disabled) then
			return Color3.fromRGB(100, 100, 100)
		elseif use(isHovering) then
			return currentBackgroundColor3:Lerp(Color3.new(0, 0, 0), 0.14)
		end
		return currentBackgroundColor3
	end)

	local uiAspectRatio = props.UIAspectRatio
	local uiAspectRatioConstraint
	if uiAspectRatio then
		uiAspectRatioConstraint = scope:New("UIAspectRatioConstraint")({
			AspectRatio = uiAspectRatio,
		})
	end

	local textButton
	textButton = scope:New("TextButton")({
		Text = text,
		Font = font,
		TextScaled = textScaled,
		TextSize = textSize,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		TextColor3 = textColor3,
		TextTransparency = textTransparency,
		TextWrapped = textWrapped,
		TextXAlignment = textXAlignment,
		TextYAlignment = textYAlignment,
		TextTruncate = textTruncate,
		TextStrokeTransparency = textStrokeTransparency,
		TextStrokeColor3 = textStrokeColor3,
		BackgroundTransparency = backgroundTransparency,
		BackgroundColor3 = backgroundColor,
		ZIndex = (props.ZIndex or 1) + 1,
		AutoButtonColor = props.OutlineEnabled == nil,

		[OnEvent("Activated")] = function()
			if props.OnClick ~= nil and not peek(disabled) then
				if props.ButtonSound then
					props.ButtonSound:Play()
				end
				props.OnClick()
			end
		end,

		[OnEvent("MouseButton1Down")] = function(a, b)
			if peek(disabled) then
				return
			end
			isHeldDown:set(true)
			local pointFromMouseEvent = ButtonFeedback.PointFromMouseEvent(a, b)
			ButtonFeedback.Ripple(textButton, pointFromMouseEvent, props.RippleColor3, props.RippleDuration)
		end,
		[OnEvent("MouseButton1Up")] = function()
			isHeldDown:set(false)
		end,

		[OnEvent("MouseEnter")] = function()
			isHovering:set(true)
			if props.HoverSound then
				props.HoverSound:Play()
			end
		end,
		[OnEvent("MouseLeave")] = function()
			isHeldDown:set(false)
			isHovering:set(false)
		end,

		[Children] = {
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = scope:Computed(function(use)
					return if use(isHovering) then use(outlineHoverColor3) else use(outlineColor3)
				end),
				Thickness = outlineThickness,
				Transparency = transparency,
			}),
			props.Children,
		},

		ClipsDescendants = true,
	})
	textButton:SetAttribute("UIKitFeedback", true)

	return scope:New("Frame")({
		Size = size,
		Position = position,
		AnchorPoint = anchorPoint,
		BackgroundTransparency = 1,
		Visible = props.Visible == nil or props.Visible,
		ZIndex = props.ZIndex or 1,
		LayoutOrder = layoutOrder,
		[scope.Children] = {
			uiAspectRatioConstraint,
			textButton,
		},
	})
end