return function(data)
	local scope = data.scope

	local result = scope:ForPairs(data.PlayerList, function(_, scope, key, value)
		return key, scope:New("Frame")({
			Size = UDim2.new(0.2, 0, 1, 0),
			BackgroundColor3 = Color3.new(0.180392, 0.180392, 0.180392),
			LayoutOrder = scope:Computed(function(use)
				return use(value.Score) * -1
			end),
			Visible = value.Visible,

			[scope.Children] = {
				scope:New("TextLabel")({
					Size = UDim2.new(0.8, 0, 0.2, 0),
					Position = UDim2.new(0.5, 0, 0.1, 0),
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					Text = value.Name,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					Font = Enum.Font.GothamBlack,
					TextScaled = true,
					ZIndex = 2,
				}),
				scope:New("TextLabel")({
					Size = UDim2.new(0.8, 0, 0.2, 0),
					Position = UDim2.new(0.5, 0, 0.9, 0),
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundTransparency = 1,
					Text = value.Score,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					Font = Enum.Font.GothamBold,
					TextScaled = true,
					ZIndex = 2,
				}),
				scope:New("UICorner")({ CornerRadius = UDim.new(0.1, 0) }),
				scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
				scope:New("ImageLabel")({
					Size = UDim2.new(0.9, 0, 0.9, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = value.Headshot,
					BackgroundColor3 = Color3.new(0.078431, 0.078431, 0.078431),

					[scope.Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0.1, 0) }),
					},
				}),
			},
		})
	end)

	local value = scope:Value(UDim2.new(0.5, 0, -1, 0))

	task.delay(0.25, function()
		value:set(UDim2.new(0.5, 0, 0, 0))
	end)

	return scope:New("Frame")({
		Size = UDim2.new(0.45, 0, 0.15, 0),
		Position = scope:Tween(value, TweenInfo.new(0.25)),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,

		[scope.Children] = {
			scope:New("TextLabel")({
				Size = UDim2.new(0.125, 0, 0.3, 0),
				Position = UDim2.new(0.5, 0, -0.05, 0),
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.new(0.113725, 0.113725, 0.113725),
				BackgroundTransparency = 0,
				Text = scope:Computed(function(use): string
					local timeLeft = use(data.TimeLeft)

					return string.format("%02d:%02d", math.floor(timeLeft / 60), timeLeft % 60)
				end),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Font = Enum.Font.GothamBlack,
				TextScaled = true,
			}),
			scope:New("Frame")({
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,

				[scope.Children] = {
					result,
					scope:New("UIListLayout")({
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0.05, 0),
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
				},
			}),
		},
	})
end