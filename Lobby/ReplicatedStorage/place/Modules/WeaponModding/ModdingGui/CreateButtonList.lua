local Fusion = require("@game/ReplicatedStorage/common/Fusion")
local New = Fusion.New
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local Computed = Fusion.Computed

return function(p)
	return New("Frame")({
		Name = "Buttons",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, -0.4),
		Size = UDim2.fromScale(1, 0.2),

		[Children] = {
			New("UIGridLayout")({
				Name = "UIGridLayout",
				CellPadding = UDim2.new(),
				CellSize = UDim2.fromScale(0.3, 1),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			New("TextButton")({
				Name = "Falloff",
				Text = "",
				AnchorPoint = Vector2.new(0, 1),
				BackgroundColor3 = Color3.fromRGB(40, 49, 63),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Position = UDim2.fromScale(0.01, 0.99),
				Size = UDim2.fromScale(0.17, 0.06),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				Visible = p.ButtonVisibility.Falloff,
				ZIndex = 5,

				[OnEvent("MouseButton1Click")] = p.onFalloff,

				[Children] = {
					New("Frame")({
						Name = "Frame",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(63, 22, 22),
						BackgroundTransparency = 0.2,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.new(1, 0, 1, -5),

						[Children] = {
							New("Frame")({
								Name = "Point",
								AnchorPoint = Vector2.new(0, 0.5),
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								BorderColor3 = Color3.fromRGB(27, 42, 53),
								Position = UDim2.fromScale(1, 0.5),
							}),

							New("TextLabel")({
								Name = "BottomLabel",
								FontFace = Font.new(
									"rbxasset://fonts/families/GothamSSm.json",
									Enum.FontWeight.Bold,
									Enum.FontStyle.Normal
								),
								Text = "FALLOFF",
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
								ZIndex = 6,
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