local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent

local font = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

return function(props)
	local scope = props.scope
	local hasDescription = props.Description ~= nil

	local frame = scope:New("Frame")({
		Name = "Button",
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 1,
		Size = if hasDescription then UDim2.fromScale(1, 0.11) else UDim2.fromScale(1, 0.08),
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
					scope:New("TextLabel")({
						Name = "Label",
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.01, 0.04),
						Size = UDim2.fromScale(0.82, 0.06),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Text = props.Text,
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),

					scope:New("UICorner")({}),

					scope:New("Frame")({
						Name = "Toggle",
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundColor3 = props.FillColor or Color3.fromRGB(49, 49, 49),
						BackgroundTransparency = 0.95,
						Position = UDim2.new(1, -3, 0.5, 0),
						Size = UDim2.fromScale(0.15, 1),

						[Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0.18, 0) }),

							scope:New("TextButton")({
								Name = "Button",
								BackgroundTransparency = 1,
								Size = UDim2.fromScale(1, 1),
								TextTransparency = 1,

								[OnEvent("MouseButton1Click")] = function()
									if props.ButtonSound then
										props.ButtonSound:Play()
									end
									if props.OnClick then
										props.OnClick()
									end
								end,

								[Children] = {
									scope:New("TextLabel")({
										Name = "Label",
										AnchorPoint = Vector2.new(0.5, 0.5),
										BackgroundTransparency = 1,
										FontFace = font,
										Position = UDim2.fromScale(0.5, 0.5),
										Size = UDim2.fromScale(0.9, 0.9),
										Text = props.ButtonText,
										TextColor3 = props.TextColor or Color3.fromRGB(255, 184, 84),
										TextScaled = true,
									}),
								},
							}),

							scope:New("UIStroke")({
								Color = props.OutlineColor or Color3.fromRGB(255, 184, 84),
								Thickness = 3,
							}),
						},
					}),

					if hasDescription then scope:New("TextLabel")({
						Name = "DescriptionLabel",
						AnchorPoint = Vector2.new(0, 1),
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.01, 0.96),
						Size = UDim2.fromScale(0.82, 0.05),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Text = props.Description,
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextTransparency = 0.5,
						TextXAlignment = Enum.TextXAlignment.Left,
					}) else nil,
				},
			}),
		},
	})

	return frame
end