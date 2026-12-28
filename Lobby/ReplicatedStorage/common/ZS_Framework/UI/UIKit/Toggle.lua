local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)
local OnEvent, peek = Fusion.OnEvent, Fusion.peek

local Theme = require("../Theme")

return function(props)
	local scope = props.scope
	local zIndex = props.ZIndex or Theme.ZIndex.Content

	local value = props.Value or scope:Value(props.Default ~= nil and props.Default)

	local position = LobbyUISpring(
		scope,
		scope:Computed(function(use)
			return if use(value) then UDim2.fromScale(1, 0.5) else UDim2.fromScale(0.4, 0.5)
		end),
		30,
		1
	)
	local backgroundTransparency = LobbyUISpring(
		scope,
		scope:Computed(function(use)
			return if use(value) then 0 else 1
		end),
		30,
		1
	)

	local hasDescription = props.Description ~= nil

	local function toggle()
		if props.ButtonSound then
			props.ButtonSound:Play()
		end
		local flag = not peek(value)
		value:set(flag)
		if props.OnChanged then
			props.OnChanged(flag)
		end
	end

	return scope:New("Frame")({
		Name = props.Name or "Toggle",
		Size = props.Size or UDim2.new(1, 0, 0, if hasDescription then 56 else 44),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = zIndex,
		Visible = props.Visible == nil or props.Visible,
		BackgroundColor3 = Theme.Menu.Panel,
		BackgroundTransparency = 0,
		Parent = props.Parent,

		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Theme.Menu.Border,
				Thickness = Theme.Menu.StrokeThickness,
			}),
			scope:New("UIGradient")({
				Color = Theme.Menu.Shade,
				Rotation = Theme.Menu.ShadeRotation,
			}),
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 6),
			}),

			scope:New("TextLabel")({
				Name = "Label",
				AnchorPoint = Vector2.new(0, if hasDescription then 0 else 0.5),
				Position = if hasDescription then UDim2.fromScale(0, 0) else UDim2.fromScale(0, 0.5),
				Size = UDim2.new(1, -80, 0, 18),
				BackgroundTransparency = 1,
				Text = props.Text or "",
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = Theme.Menu.Text,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = zIndex + 1,
			}),

			if hasDescription
				then scope:New("TextLabel")({
					Name = "Description",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.new(1, -80, 0, 14),
					BackgroundTransparency = 1,
					Text = props.Description,
					Font = Theme.Menu.Fonts.Body,
					TextColor3 = Theme.Menu.TextMuted,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = zIndex + 1,
				})
				else nil,

			scope:New("TextButton")({
				Name = "Switch",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.fromScale(1, 0.5),
				Size = UDim2.fromOffset(56, 24),
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Menu.Text,
				BackgroundTransparency = 0.95,
				Text = "",
				ZIndex = zIndex + 1,

				[OnEvent("Activated")] = toggle,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.17, 0) }),
					scope:New("UIStroke")({
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Theme.Menu.Border,
						Thickness = Theme.Menu.StrokeThickness,
					}),

					scope:New("Frame")({
						Name = "Fill",
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Theme.Menu.Accent,
						BackgroundTransparency = backgroundTransparency,
						ZIndex = zIndex + 1,
						[scope.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0.17, 0) }),
						},
					}),

					scope:New("Frame")({
						Name = "Knob",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = position,
						Size = UDim2.fromScale(0.4, 0.84),
						SizeConstraint = Enum.SizeConstraint.RelativeYY,
						BackgroundColor3 = Theme.Menu.Text,
						ZIndex = zIndex + 2,
						[scope.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
						},
					}),
				},
			}),
		},
	})
end