local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Children = require(ReplicatedStorage.Packages.Fusion).Children

local font = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

return function(p)
	local scope = p.scope

	return scope:New("Frame")({
		Name = "BindsHeader",
		BackgroundTransparency = 1,
		LayoutOrder = p.LayoutOrder or 1,
		Size = UDim2.fromScale(1, 0.09),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,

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
						Position = UDim2.fromScale(0.01, 0.5),
						Size = UDim2.fromScale(0.5, 0.9),
						Text = "PRESS TO BIND",
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),

					scope:New("ImageLabel")({
						Name = "KeyboardLabel",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://13693390115",
						ImageColor3 = Color3.fromRGB(255, 184, 84),
						Position = UDim2.new(0.695, -4, 0.5, 0),
						Size = UDim2.fromScale(0.06, 0.06),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
					}),

					scope:New("ImageLabel")({
						Name = "MouseLabel",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://13693587767",
						ImageColor3 = Color3.fromRGB(255, 184, 84),
						Position = UDim2.new(0.815, -2, 0.5, 0),
						Size = UDim2.fromScale(0.06, 0.06),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
					}),

					scope:New("ImageLabel")({
						Name = "GamepadLabel",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://13693666926",
						ImageColor3 = Color3.fromRGB(255, 184, 84),
						Position = UDim2.fromScale(0.935, 0.5),
						Size = UDim2.fromScale(0.06, 0.06),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
					}),
				},
			}),
		},
	})
end