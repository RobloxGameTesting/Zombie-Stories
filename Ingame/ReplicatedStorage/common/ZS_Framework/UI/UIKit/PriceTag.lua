local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local Theme = require("../Theme")

return function(props)
	local scope = props.scope
	local zIndex = props.ZIndex or Theme.ZIndex.Buttons

	return scope:New("Frame")({
		Name = props.Name or "PriceTag",
		Size = props.Size or UDim2.fromOffset(132, 34),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = zIndex,
		Visible = props.Visible == nil or props.Visible,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = props.Parent,

		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = props.StrokeColor3 or Theme.Menu.NavigationColors.Play.Accent,
				Thickness = Theme.Stroke.Thin,
			}),
			scope:New("Frame")({
				Name = "GradientFill",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = props.BackgroundColor3 or Theme.Menu.NavigationColors.Play.Fill,
				BorderSizePixel = 0,
				ZIndex = zIndex,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					scope:New("UIGradient")({
						Color = props.GradientColor or Theme.Menu.NavigationColors.Play.Gradient,
						Rotation = Theme.Menu.ShadeRotation,
					}),
				},
			}),
			scope:New("TextLabel")({
				Name = "Label",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = props.Text,
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = props.TextColor3 or Theme.Menu.Positive,
				TextSize = props.TextSize or 14,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = zIndex + 1,
			}),
			props.Children,
		},
	})
end