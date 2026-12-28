local Fusion = require("@game/ReplicatedStorage/common/Fusion")
local New, Children, OnEvent = Fusion.New, Fusion.Children, Fusion.OnEvent

return function(p)
	return New("Frame")({
		Name = "DamageGraph",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = p.isOpen,
		ZIndex = 10,

		[Children] = {
			New("TextButton")({
				Name = "Exit",
				Text = "",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(40, 49, 63),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Position = UDim2.fromScale(0.935, -0.1),
				Size = UDim2.fromScale(0.3, 0.15),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				ZIndex = 15,

				[OnEvent("MouseButton1Click")] = p.onClose,

				[Children] = {
					New("Frame")({
						Name = "Frame",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(63, 22, 22),
						BackgroundTransparency = 0.2,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.new(1, 0, 1, -5),
						ZIndex = 13,

						[Children] = {
							New("Frame")({
								Name = "Point",
								AnchorPoint = Vector2.new(0, 0.5),
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								BorderColor3 = Color3.fromRGB(27, 42, 53),
								Position = UDim2.fromScale(1, 0.5),
								ZIndex = 14,
							}),

							New("TextLabel")({
								Name = "BottomLabel",
								FontFace = Font.new(
									"rbxasset://fonts/families/GothamSSm.json",
									Enum.FontWeight.Bold,
									Enum.FontStyle.Normal
								),
								Text = "CLOSE",
								TextColor3 = Color3.fromRGB(255, 169, 169),
								TextScaled = true,
								TextSize = 14,
								TextWrapped = true,
								TextXAlignment = Enum.TextXAlignment.Left,
								AnchorPoint = Vector2.new(0, 0.5),
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								BorderColor3 = Color3.fromRGB(27, 42, 53),
								Position = UDim2.fromScale(0.08, 0.5),
								Size = UDim2.fromScale(0.88, 0.9),
								ZIndex = 16,
							}),

							New("UIGradient")({
								Name = "UIGradient",
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
									ColorSequenceKeypoint.new(0.536, Color3.fromRGB(255, 255, 255)),
									ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
								}),
								Rotation = 90,
							}),

							New("UICorner")({ Name = "UICorner" }),
						},
					}),
				},
			}),
		},
	})
end