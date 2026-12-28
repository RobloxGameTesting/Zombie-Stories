local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local OnEvent, peek = Fusion.OnEvent, Fusion.peek

local Theme = require("../Theme")
local ButtonFeedback = require(script.Parent.ButtonFeedback)
local UISounds = require(script.Parent.UISounds)

return function(props)
	local scope = props.scope
	local zIndex = props.ZIndex or Theme.ZIndex.Content
	local v =
		if type(props.Selected) == "boolean" then scope:Value(props.Selected) else props.Selected or scope:Value(false)
	local state =
		if type(props.Disabled) == "boolean" then scope:Value(props.Disabled) else props.Disabled or scope:Value(false)
	local accentColor3 = props.AccentColor3 or Theme.Menu.Accent
	local value = scope:Value(false)

	local backgroundColor = scope:Computed(function(use)
		local backgroundColor
		if use(state) then
			backgroundColor = props.DisabledBackgroundColor3 or Theme.Menu.PanelInset
		elseif use(v) then
			backgroundColor = props.SelectedBackgroundColor3 or Theme.Menu.Selected
		else
			backgroundColor = props.UnselectedBackgroundColor3 or Color3.fromRGB(0, 0, 0)
		end

		local currentBackgroundColor = use(backgroundColor)
		if not use(state) and use(value) then
			return (currentBackgroundColor:Lerp(Color3.new(0, 0, 0), 0.14))
		end
		return currentBackgroundColor
	end)
	local backgroundTransparency = scope:Computed(function(use)
		if use(state) then
			return props.DisabledBackgroundTransparency or 0.35
		end
		if use(v) then
			return props.SelectedBackgroundTransparency or 0
		end
		return props.UnselectedBackgroundTransparency or 0.8
	end)
	local color = scope:Computed(function(use)
		if use(state) then
			return props.DisabledStrokeColor3 or Theme.Menu.Border
		end
		local result = use(v)

		local strokeColor
		if result then
			strokeColor = props.SelectedStrokeColor3 or accentColor3
		else
			strokeColor = props.UnselectedStrokeColor3 or Theme.Menu.BorderUnselected
		end

		local strokeHoverColor
		if result then
			strokeHoverColor = props.SelectedStrokeHoverColor3 or strokeColor
		else
			strokeHoverColor = props.UnselectedStrokeHoverColor3 or strokeColor
		end
		return if use(value) then use(strokeHoverColor) else use(strokeColor)
	end)
	local thickness = scope:Computed(function(use)
		if use(state) then
			return props.DisabledStrokeThickness or Theme.Stroke.Medium
		end
		if use(v) then
			return props.SelectedStrokeThickness or Theme.Stroke.Medium
		end
		return props.UnselectedStrokeThickness or Theme.Stroke.Medium
	end)
	local textColor = scope:Computed(function(use)
		if use(state) then
			return props.DisabledTextColor3 or Theme.Menu.TextMuted
		end
		if use(v) then
			return props.SelectedTextColor3 or Theme.Menu.Text
		end
		return props.UnselectedTextColor3 or Theme.Menu.Text
	end)

	local list = {
		scope:New("UICorner")({ CornerRadius = Theme.Menu.CornerScale }),
		if props.GradientColor ~= nil
			then scope:New("UIGradient")({
				Color = props.GradientColor,
				Rotation = props.GradientRotation or Theme.Menu.ShadeRotation,
			})
			else nil,

		scope:New("UIStroke")({
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = color,
			Thickness = thickness,
		}),
	}

	if props.Text ~= nil then
		table.insert(
			list,
			scope:New("TextLabel")({
				Name = "Label",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = props.Text,
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = textColor,
				TextTransparency = props.TextTransparency or 0,
				TextScaled = true,
				TextWrapped = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = zIndex + 1,
				[scope.Children] = {
					scope:New("UIPadding")({
						PaddingLeft = UDim.new(0, 6),
						PaddingRight = UDim.new(0, 6),
						PaddingTop = UDim.new(0, 4),
						PaddingBottom = UDim.new(0, 4),
					}),
					scope:New("UITextSizeConstraint")({ MaxTextSize = props.TextMaxSize or 18 }),
				},
			})
		)
	end

	if props.Children ~= nil then
		table.insert(list, props.Children)
	end

	local textButton
	textButton = scope:New("TextButton")({
		Name = props.Name or "CategoryButton",
		Size = props.Size or UDim2.new(1, 0, 0, 44),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = zIndex,
		Visible = props.Visible == nil or props.Visible,
		Parent = props.Parent,
		AutoButtonColor = false,
		Text = "",
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = backgroundTransparency,
		[OnEvent("Activated")] = function()
			if peek(state) then
				return
			end
			(props.ButtonSound or UISounds.ClickSound):Play()
			if props.OnClick then
				props.OnClick()
			end
		end,
		[OnEvent("MouseButton1Down")] = function()
			if not peek(state) then
				ButtonFeedback.Ripple(textButton)
			end
		end,
		[OnEvent("MouseEnter")] = function()
			value:set(true)
			if not peek(state) then
				(props.HoverSound or UISounds.HoverSound):Play()
			end
		end,
		[OnEvent("MouseLeave")] = function()
			value:set(false)
		end,

		[scope.Children] = list,
	})
	return textButton
end