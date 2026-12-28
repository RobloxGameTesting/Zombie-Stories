local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Children = require(ReplicatedStorage.Packages.Fusion).Children

local function CanvasFrame(data)
	local scope = data.scope
	local isLeft = data.isLeft

	return scope:New("CanvasGroup")({
		Name = isLeft and "LeftCanvas" or "RightCanvas",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		GroupColor3 = data.groupColor3 or Color3.fromRGB(255, 255, 255),
		GroupTransparency = data.groupTransparency,
		Position = if isLeft then UDim2.fromScale(0, 0) else UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(0.5, 1),
		Visible = data.visible,

		[Children] = {
			scope:New("ImageLabel")({
				Name = "RedGlowImage",
				AnchorPoint = if isLeft then Vector2.new(0, 0) else Vector2.new(1, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Image = "rbxassetid://12799025513",
				Position = if isLeft then UDim2.fromScale(0, 0) else UDim2.fromScale(1, 0),
				Rotation = data.rotation,
				Size = UDim2.fromScale(2, 1),
				ZIndex = 2,

				[Children] = {
					scope:New("UIGradient")({
						Name = "UIGradient",
						Rotation = data.gradientRotation,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.5, 0),
							NumberSequenceKeypoint.new(0.502, 1),
							NumberSequenceKeypoint.new(1, 1),
						}),
					}),
				},
			}),
		},
	})
end

return CanvasFrame