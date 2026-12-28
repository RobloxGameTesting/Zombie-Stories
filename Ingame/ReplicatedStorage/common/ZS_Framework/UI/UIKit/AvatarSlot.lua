local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local Theme = require("../Theme")

return function(props)
	local scope = props.scope
	local zIndex = props.ZIndex or Theme.ZIndex.Content

	return scope:New("ImageLabel")({
		Name = props.Name or "AvatarSlot",
		Size = props.Size or UDim2.fromOffset(48, 48),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = zIndex,
		BackgroundColor3 = Theme.Menu.PanelInset,
		BackgroundTransparency = props.BackgroundTransparency or 0,
		Image = props.Thumb or "",
		ImageTransparency = props.ImageTransparency or 0,

		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = props.CornerRadius or UDim.new(0, Theme.Menu.CornerRadius) }),
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = props.BorderColor3 or Theme.Menu.Border,
				Thickness = props.BorderThickness or Theme.Menu.StrokeThickness,
				Transparency = props.StrokeTransparency or 0,
			}),

			scope:New("TextLabel")({
				Name = "Leader",
				Visible = props.IsLeader ~= nil and props.IsLeader,
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.fromScale(0.04, 0.02),
				Size = UDim2.fromScale(0.42, 0.42),
				BackgroundTransparency = 1,
				Text = "★",
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.Positive,
				TextScaled = true,
				ZIndex = zIndex + 1,

				[scope.Children] = {
					scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1 }),
				},
			}),
		},
	})
end