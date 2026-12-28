local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)
local OnEvent, peek = Fusion.OnEvent, Fusion.peek

local Theme = require("../Theme")
local ButtonFeedback = require(script.Parent.ButtonFeedback)
local UISounds = require(script.Parent.UISounds)

return function(props)
	local scope = props.scope
	local backgroundColor3 = props.BackgroundColor3 or Theme.Menu.Panel
	local strokeColor3 = props.StrokeColor3 or Theme.Menu.Border
	local state = props.InteractionEnabled == nil or props.InteractionEnabled
	local scopeState = scope:Value(false)
	local hasOnClick = props.OnClick ~= nil
		or props.HoverScale ~= nil
		or props.HoverSheen == true
		or props.OnHoverChanged ~= nil

	local color = if hasOnClick
		then scope:Computed(function(use)
			return if use(scopeState) then use(props.StrokeHoverColor3 or strokeColor3) else use(strokeColor3)
		end)
		else strokeColor3

	local scale = if props.HoverScale
		then LobbyUISpring(
			scope,
			scope:Computed(function(use)
				return if use(scopeState) then props.HoverScale else 1
			end),
			28,
			1
		)
		else nil

	local function setHovering(hovering: boolean) -- 3 equivalent calls inferred from this helper
		if hovering and not peek(state) then
			return
		end
		if peek(scopeState) == hovering then
			return
		end
		scopeState:set(hovering)
		if props.OnHoverChanged then
			props.OnHoverChanged(hovering)
		end
	end

	if props.InteractionEnabled ~= nil and type(props.InteractionEnabled) ~= "boolean" then
		scope:Observer(props.InteractionEnabled):onChange(function()
			if not peek(state) then
				setHovering(false) -- inferred equivalent call
			end
		end)
	end
	local offset = if props.HoverSheen
		then LobbyUISpring(
			scope,
			scope:Computed(function(use)
				return if use(scopeState) then Vector2.new(0.75, 0) else Vector2.new(-0.75, 0)
			end),
			24,
			1
		)
		else nil

	local uiGradient
	if props.Shade ~= false then
		uiGradient = scope:New("UIGradient")({
			Color = props.GradientColor or Theme.Menu.Shade,
			Rotation = props.GradientRotation or Theme.Menu.ShadeRotation,
		})
	end

	local list = {
		if scale then scope:New("UIScale")({ Scale = scale }) else nil,
		scope:New("UICorner")({
			CornerRadius = props.CornerRadius or UDim.new(0, Theme.Menu.CornerRadius),
		}),
		scope:New("UIStroke")({
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = color,
			Thickness = props.StrokeThickness or Theme.Stroke.Medium,
			Transparency = props.StrokeTransparency or 0,
		}),
		uiGradient,
		props.Children,
		if props.HoverSheen then scope:New("Frame")({
			Name = "HoverSheen",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.9,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = (props.ZIndex or Theme.ZIndex.Content) + 1,
			[scope.Children] = {
				scope:New("UICorner")({
					CornerRadius = props.CornerRadius or UDim.new(0, Theme.Menu.CornerRadius),
				}),
				scope:New("UIGradient")({
					Offset = offset,
					Rotation = 18,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, 0.4),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			},
		}) else nil,
	}

	local props2 = {
		Name = props.Name or "Card",
		Size = props.Size or UDim2.new(1, 0, 0, 64),
		AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.None,
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		BackgroundColor3 = backgroundColor3,
		BackgroundTransparency = props.BackgroundTransparency or 0,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = props.ZIndex or Theme.ZIndex.Content,
		Visible = props.Visible == nil or props.Visible,
		ClipsDescendants = props.ClipsDescendants or false,
		Active = if hasOnClick
			then scope:Computed(function(use)
				return use(state)
			end)
			else false,

		Parent = props.Parent,

		[scope.Children] = list,
	}
	if hasOnClick then
		props2[OnEvent("MouseEnter")] = function()
			if not peek(state) then
				return
			end
			setHovering(true) -- inferred equivalent call
			if props.OnClick and peek(scopeState) then
				UISounds.Hover()
			end
		end
		props2[OnEvent("MouseLeave")] = function()
			setHovering(false) -- inferred equivalent call
		end
	end

	if props.OnClick then
		props2.BackgroundColor3 = scope:Computed(function(use)
			local currentBackgroundColor3 = use(backgroundColor3)
			if use(scopeState) then
				return (currentBackgroundColor3:Lerp(Color3.new(0, 0, 0), 0.14))
			end
			return currentBackgroundColor3
		end)
		local textButton
		props2.Text = ""
		props2.AutoButtonColor = false
		props2[OnEvent("MouseButton1Down")] = function()
			if peek(state) then
				ButtonFeedback.Ripple(textButton)
			end
		end
		props2[OnEvent("Activated")] = function()
			if not peek(state) then
				return
			end
			UISounds.Click()
			if props.OnClick then
				props.OnClick()
			end
		end
		textButton = scope:New("TextButton")(props2)
		return textButton
	end

	return scope:New("Frame")(props2)
end