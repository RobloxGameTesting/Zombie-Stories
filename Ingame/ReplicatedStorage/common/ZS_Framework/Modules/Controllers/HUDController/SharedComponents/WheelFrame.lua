local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Children = require(ReplicatedStorage.Packages.Fusion).Children

local function WheelFrame(data)
	local scope = data.scope
	local isLeft = data.isLeft

	local rotation = scope:Computed(function(use): number
		local rotation = use(data.rotation)
		if isLeft then
			return math.max(180, rotation)
		end
		return math.min(180, rotation)
	end)

	local imageColor = scope:Computed(function(use)
		if data.wheelColor then
			return use(data.wheelColor)
		end
		return Color3.fromRGB(101, 206, 255)
	end)

	return scope:New("Frame")({
		Name = isLeft and "LeftFrame" or "RightFrame",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		ClipsDescendants = true,
		Position = if isLeft then UDim2.fromScale(0, 0) else UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(0.5, 1),
		ZIndex = 2,

		[Children] = {
			scope:New("ImageLabel")({
				Name = "WheelImage",
				AnchorPoint = if isLeft then Vector2.new(0, 0) else Vector2.new(1, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Image = "rbxassetid://13676717187",
				ImageColor3 = imageColor,
				Position = if isLeft then UDim2.fromScale(0, 0) else UDim2.fromScale(1, 0),
				Size = UDim2.fromScale(2, 1),

				[Children] = {
					scope:New("UIGradient")({
						Name = "UIGradient",
						Rotation = rotation,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.5, 1),
							NumberSequenceKeypoint.new(0.501, 0),
							NumberSequenceKeypoint.new(1, 0),
						}),
					}),
				},
			}),
		},
	})
end

return WheelFrame