local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Children = require(ReplicatedStorage.Packages.Fusion).Children

local font = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

return function(props)
	local scope = props.scope
	local visible = props.Description ~= nil

	return scope:New("Frame")({
		Name = "Bind",
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 1,
		Size = UDim2.fromScale(1, 0.16),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		Visible = props.Visible == nil or props.Visible,

		[Children] = {
			scope:New("Frame")({
				Name = "Frame",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(),
				BackgroundTransparency = 0.8,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.99, 0.85),

				[Children] = {
					scope:New("UICorner")({}),

					scope:New("TextLabel")({
						Name = "Label",
						AnchorPoint = Vector2.new(0, 0.5),
						BackgroundTransparency = 1,
						FontFace = font,
						Position = if visible then UDim2.fromScale(0.01, 0.33) else UDim2.fromScale(0.01, 0.5),
						Size = UDim2.fromScale(0.62, 0.07),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Text = props.Text,
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),

					scope:New("TextLabel")({
						Name = "DescriptionLabel",
						AnchorPoint = Vector2.new(0, 1),
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.01, 0.83),
						Size = UDim2.fromScale(0.8, 0.04),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Text = if visible then props.Description else "",
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextTransparency = 0.5,
						TextXAlignment = Enum.TextXAlignment.Left,
						Visible = visible,
					}),

					scope:New("ImageButton")({
						Name = "GamepadButton",
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundColor3 = Color3.fromRGB(107, 107, 107),
						BackgroundTransparency = 0.9,
						Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
						ImageTransparency = 1,
						Position = UDim2.fromScale(0.99, 0.5),
						Size = UDim2.fromScale(0.11, 0.11),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,

						[Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0.1, 0) }),
							scope:New("UIStroke")({ Color = Color3.fromRGB(255, 184, 84) }),
						},
					}),

					scope:New("ImageButton")({
						Name = "MouseButton",
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundColor3 = Color3.fromRGB(107, 107, 107),
						BackgroundTransparency = 0.9,
						Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
						ImageTransparency = 1,
						Position = UDim2.new(0.87, -2, 0.5, 0),
						Size = UDim2.fromScale(0.11, 0.11),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,

						[Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0.1, 0) }),
							scope:New("UIStroke")({ Color = Color3.fromRGB(255, 184, 84) }),
						},
					}),

					scope:New("ImageButton")({
						Name = "KeyboardButton",
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundColor3 = Color3.fromRGB(107, 107, 107),
						BackgroundTransparency = 0.9,
						Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
						ImageTransparency = 1,
						Position = UDim2.new(0.75, -4, 0.5, 0),
						Size = UDim2.fromScale(0.11, 0.11),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,

						[Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0.1, 0) }),
							scope:New("UIStroke")({ Color = Color3.fromRGB(255, 184, 84) }),
						},
					}),
				},
			}),
		},
	})
end