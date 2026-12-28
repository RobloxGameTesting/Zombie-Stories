local Fusion = require(game.ReplicatedStorage.Packages.Fusion)
local scope = Fusion.scoped(Fusion)
local Children = Fusion.Children

return scope:New("ScreenGui")({
	Name = "Edit",
	IgnoreGuiInset = true,
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

	[Children] = {
		scope:New("Frame")({
			Name = "Frame",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(1, 21, 40),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(405, 0),

			[Children] = {
				scope:New("TextLabel")({
					Name = "TextLabel",
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					FontFace = Font.new("rbxasset://fonts/families/Nunito.json"),
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.fromOffset(364, 50),
					Text = "Tap on a button to edit",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
				}),

				scope:New("TextButton")({
					Name = "Save",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(31, 207, 0),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(26, 122, 0),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(202, 100),
					Size = UDim2.fromOffset(102, 50),
					Text = "Save",
					TextColor3 = Color3.fromRGB(0, 0, 0),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 22,
						}),
					},
				}),

				scope:New("TextButton")({
					Name = "Dec",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(75, 104, 139),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(66, 92, 122),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(101, 100),
					Size = UDim2.fromOffset(101, 50),
					Text = "-",
					TextColor3 = Color3.fromRGB(0, 0, 0),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
				}),

				scope:New("TextButton")({
					Name = "Cancel",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(188, 0, 0),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(122, 0, 0),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(304, 100),
					Size = UDim2.fromOffset(102, 50),
					Text = "Cancel",
					TextColor3 = Color3.fromRGB(0, 0, 0),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 22,
						}),
					},
				}),

				scope:New("TextButton")({
					Name = "Incr",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(75, 104, 139),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(66, 92, 122),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(0, 100),
					Size = UDim2.fromOffset(101, 50),
					Text = "+",
					TextColor3 = Color3.fromRGB(0, 0, 0),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
				}),

				scope:New("TextButton")({
					Name = "Reset",
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundColor3 = Color3.fromRGB(188, 94, 0),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(122, 81, 0),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.new(0.5, 0, 0, 150),
					Size = UDim2.fromOffset(102, 50),
					Text = "Reset",
					TextColor3 = Color3.fromRGB(0, 0, 0),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 22,
						}),
					},
				}),

				scope:New("Frame")({
					Name = "Frame",
					BackgroundColor3 = Color3.fromRGB(1, 21, 40),
					BackgroundTransparency = 0.25,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.fromOffset(405, 50),
					ZIndex = 0,
				}),
			},
		}),

		scope:New("Frame")({
			Name = "Options",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(1, 21, 40),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Position = UDim2.new(0.5, 0, 0, 50),
			Size = UDim2.fromOffset(306, 0),

			[Children] = {
				scope:New("TextButton")({
					Name = "Save",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(18, 188, 0),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(13, 138, 0),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(0, 50),
					Size = UDim2.fromOffset(102, 50),
					Text = "Save",
					TextColor3 = Color3.fromRGB(0, 0, 0),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 22,
						}),
					},
				}),

				scope:New("TextButton")({
					Name = "Cancel",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(188, 0, 0),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(122, 0, 0),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(102, 50),
					Size = UDim2.fromOffset(102, 50),
					Text = "Cancel",
					TextColor3 = Color3.fromRGB(0, 0, 0),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 22,
						}),
					},
				}),

				scope:New("TextButton")({
					Name = "Reset",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(188, 94, 0),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(122, 81, 0),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(204, 50),
					Size = UDim2.fromOffset(102, 50),
					Text = "Reset",
					TextColor3 = Color3.fromRGB(0, 0, 0),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 22,
						}),
					},
				}),
			},
		}),

		scope:New("Frame")({
			Name = "Presets",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(1, 21, 40),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Position = UDim2.new(0.5, 0, 0, 100),
			Size = UDim2.fromOffset(306, 0),

			[Children] = {
				scope:New("TextLabel")({
					Name = "HintLabel",
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					FontFace = Font.new("rbxasset://fonts/families/Nunito.json"),
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.fromOffset(306, 20),
					Text = "Hold to save preset, tap to load",
					TextColor3 = Color3.fromRGB(180, 180, 180),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 14,
						}),
					},
				}),

				scope:New("TextButton")({
					Name = "Preset1",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(75, 104, 139),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(66, 92, 122),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(0, 70),
					Size = UDim2.fromOffset(102, 50),
					Text = "Preset 1",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 18,
						}),
					},
				}),

				scope:New("TextButton")({
					Name = "Preset2",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(75, 104, 139),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(66, 92, 122),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(102, 70),
					Size = UDim2.fromOffset(102, 50),
					Text = "Preset 2",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 18,
						}),
					},
				}),

				scope:New("TextButton")({
					Name = "Preset3",
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = Color3.fromRGB(75, 104, 139),
					BackgroundTransparency = 0.75,
					BorderColor3 = Color3.fromRGB(66, 92, 122),
					BorderMode = Enum.BorderMode.Inset,
					BorderSizePixel = 5,
					FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json"),
					Position = UDim2.fromOffset(204, 70),
					Size = UDim2.fromOffset(102, 50),
					Text = "Preset 3",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,

					[Children] = {
						scope:New("UITextSizeConstraint")({
							Name = "UITextSizeConstraint",
							MaxTextSize = 18,
						}),
					},
				}),
			},
		}),
	},
})