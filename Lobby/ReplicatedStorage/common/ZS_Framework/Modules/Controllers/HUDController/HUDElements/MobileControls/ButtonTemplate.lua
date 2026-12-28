local Fusion = require(game.ReplicatedStorage.Packages.Fusion)
local scope = Fusion.scoped(Fusion)
local Children = Fusion.Children

return scope:New("ImageButton")({
	Name = "ButtonTemplate",
	Active = false,
	BackgroundTransparency = 1,
	BorderColor3 = Color3.fromRGB(27, 42, 53),
	Image = "rbxasset://textures/ui/TouchControlsSheet.png",
	ImageRectSize = Vector2.new(220, 220),
	Position = UDim2.new(0.5, -35, 0.5, -35),
	Selectable = false,
	Size = UDim2.fromOffset(70, 70),

	[Children] = {
		scope:New("TextLabel")({
			Name = "TextLabel",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			FontFace = Font.new("rbxasset://fonts/families/Zekton.json"),
			Position = UDim2.fromScale(0.15, 0.307),
			Size = UDim2.fromScale(0.7, 0.386),
			Text = "AIM",
			TextColor3 = Color3.fromRGB(182, 182, 182),
			TextScaled = true,
			TextSize = 14,
			TextStrokeTransparency = 0.8,
			TextWrapped = true,
		}),

		scope:New("ImageLabel")({
			Name = "ImageLabel",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.7, 0.7),
		}),

		scope:New("UIScale")({ Name = "UIScale" }),
	},
})