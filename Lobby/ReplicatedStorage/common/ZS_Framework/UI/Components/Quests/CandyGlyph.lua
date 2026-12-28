return function(p)
	local scope = p.scope
	local zIndex = p.ZIndex or 1
	return scope:New("Frame")({
		Name = "CandyIcon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		[scope.Children] = {
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize }),
			scope:New("Frame")({
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.62, 0.62),
				BackgroundColor3 = Color3.fromRGB(255, 138, 30),
				BorderSizePixel = 0,
				ZIndex = zIndex + 1,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
					scope:New("UIStroke")({ Color = Color3.new(1, 1, 1), Thickness = 1.5 }),
				},
			}),
			scope:New("Frame")({
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 0.3),
				BackgroundColor3 = Color3.fromRGB(183, 95, 255),
				BorderSizePixel = 0,
				ZIndex = zIndex,
				[scope.Children] = { scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }) },
			}),
		},
	})
end