local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local New, Children = Fusion.New, Fusion.Children

return New("Frame")({
	Name = "Header",
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 1,
	BorderColor3 = Color3.fromRGB(27, 42, 53),
	Size = UDim2.fromScale(1, 0.065),

	[Children] = {
		New("UICorner")({
			Name = "UICorner",
			CornerRadius = UDim.new(0.3, 0),
		}),

		New("TextLabel")({
			Name = "TextLabel",
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.99, 0),
			Size = UDim2.fromScale(0.15, 1),
			Text = "SETTINGS",
			TextColor3 = Color3.fromRGB(255, 184, 84),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
		}),

		New("TextButton")({
			Name = "Exit",
			Active = false,
			AnchorPoint = Vector2.new(1, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			LayoutOrder = 1000,
			Position = UDim2.new(1, 5, 0, -10),
			Size = UDim2.fromOffset(35, 35),
			Visible = false,

			[Children] = {
				New("ImageLabel")({
					Name = "WeaponStats",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					Image = "rbxassetid://2851926732",
					ImageColor3 = Color3.fromRGB(255, 73, 73),
					LayoutOrder = -1,
					Position = UDim2.fromScale(0.5, 0.5),
					ScaleType = Enum.ScaleType.Slice,
					Selectable = true,
					Size = UDim2.fromScale(1, 1),
					SliceCenter = Rect.new(12, 12, 12, 12),

					[Children] = {
						New("ImageLabel")({
							Name = "Fill",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1,
							BorderColor3 = Color3.fromRGB(27, 42, 53),
							Image = "rbxassetid://2851928361",
							ImageColor3 = Color3.fromRGB(49, 49, 49),
							Position = UDim2.fromScale(0.5, 0.5),
							ScaleType = Enum.ScaleType.Slice,
							Size = UDim2.new(1, -10, 1, -10),
							SliceCenter = Rect.new(7, 7, 7, 7),
						}),

						New("TextLabel")({
							Name = "Label",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1,
							BorderColor3 = Color3.fromRGB(27, 42, 53),
							FontFace = Font.new(
								"rbxasset://fonts/families/SourceSansPro.json",
								Enum.FontWeight.Bold,
								Enum.FontStyle.Normal
							),
							Position = UDim2.fromScale(0.525, 0.5),
							Size = UDim2.fromScale(0.85, 0.8),
							Text = "X",
							TextColor3 = Color3.fromRGB(255, 73, 73),
							TextScaled = true,
							TextSize = 14,
							TextWrapped = true,

							[Children] = {
								New("UITextSizeConstraint")({
									Name = "UITextSizeConstraint",
									MaxTextSize = 20,
								}),
							},
						}),
					},
				}),
			},
		}),
	},
})