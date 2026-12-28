local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Children = require(ReplicatedStorage.Packages.Fusion).Children

local font = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

return function(scope, flag: boolean?)
	return scope:New("ScreenGui")({
		Name = "SettingsGui",
		Enabled = false,
		ResetOnSpawn = false,
		DisplayOrder = 400,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

		[Children] = {
			scope:New("Frame")({
				Name = "Panel",
				Visible = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(17, 37, 63),
				BackgroundTransparency = if flag then 0 else 0.1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1.2, 0.78),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,

				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.015, 0) }),

					scope:New("Frame")({
						Name = "Background",
						BackgroundColor3 = Color3.fromRGB(14, 33, 50),
						BorderSizePixel = 0,
						Size = UDim2.fromScale(1.538, 1),
						SizeConstraint = Enum.SizeConstraint.RelativeYY,
						Visible = false,
						ZIndex = 0,
					}),

					scope:New("Frame")({
						Name = "Header",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 0.065),

						[Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0.3, 0) }),

							scope:New("TextLabel")({
								Name = "TextLabel",
								AnchorPoint = Vector2.new(1, 0),
								BackgroundTransparency = 1,
								FontFace = font,
								Position = UDim2.fromScale(0.99, 0),
								Size = UDim2.fromScale(0.15, 1),
								Text = "SETTINGS",
								TextColor3 = Color3.fromRGB(255, 184, 84),
								TextScaled = true,
							}),

							scope:New("TextButton")({
								Name = "Exit",
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundColor3 = Color3.fromRGB(255, 73, 73),
								Position = UDim2.fromScale(1, -0.15),
								Size = UDim2.fromScale(1, 1),
								SizeConstraint = Enum.SizeConstraint.RelativeYY,
								AutoButtonColor = false,
								Text = "",

								[Children] = {
									scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),

									scope:New("Frame")({
										Name = "Fill",
										AnchorPoint = Vector2.new(0.5, 0.5),
										BackgroundColor3 = Color3.fromRGB(49, 49, 49),
										Position = UDim2.fromScale(0.5, 0.5),
										Size = UDim2.fromScale(0.8, 0.8),

										[Children] = {
											scope:New("UICorner")({
												CornerRadius = UDim.new(0.2, 0),
											}),
										},
									}),

									scope:New("TextLabel")({
										Name = "Label",
										AnchorPoint = Vector2.new(0.5, 0.5),
										BackgroundTransparency = 1,
										FontFace = font,
										Text = "X",
										TextColor3 = Color3.fromRGB(255, 73, 73),
										TextScaled = true,
										Position = UDim2.fromScale(0.5, 0.5),
										Size = UDim2.fromScale(1, 1),
									}),
								},
							}),
						},
					}),

					scope:New("Frame")({
						Name = "Container",
						AnchorPoint = Vector2.new(1, 1),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.995, 1),
						Size = UDim2.fromScale(0.695, 0.945),

						[Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0.016, 0) }),
						},
					}),

					scope:New("Frame")({
						Name = "Tabs",
						AnchorPoint = Vector2.new(0, 1),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0, 1),
						Size = UDim2.fromScale(0.296, 1),

						[Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0.035, 0) }),

							scope:New("ScrollingFrame")({
								Name = "Frame",
								AutomaticCanvasSize = Enum.AutomaticSize.Y,
								BackgroundTransparency = 1,
								CanvasSize = UDim2.new(),
								ScrollBarImageColor3 = Color3.fromRGB(16, 16, 16),
								ScrollBarThickness = 0,
								ScrollingDirection = Enum.ScrollingDirection.Y,
								Selectable = false,
								Size = UDim2.fromScale(1, 1),

								[Children] = {
									scope:New("UIListLayout")({
										SortOrder = Enum.SortOrder.LayoutOrder,
									}),
								},
							}),

							scope:New("Frame")({
								Name = "Background",
								BackgroundTransparency = 1,
								ClipsDescendants = true,
								Size = UDim2.fromScale(1, 1),
								ZIndex = 0,

								[Children] = {
									scope:New("Frame")({
										Name = "CurvedFrame",
										BackgroundColor3 = Color3.new(),
										BackgroundTransparency = 0.9,
										Size = UDim2.fromScale(1.2, 1),

										[Children] = {
											scope:New("UICorner")({ CornerRadius = UDim.new(0.028, 0) }),
										},
									}),
								},
							}),
						},
					}),

					scope:New("UIGradient")({
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(95, 95, 95)),
						}),
						Rotation = 90,
					}),
				},
			}),
		},
	})
end