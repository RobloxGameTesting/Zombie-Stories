local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local peek = Fusion.peek

local font = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

return function(props)
	local scope = props.scope
	local state = scope:Value(props.Default)

	local position = LobbyUISpring(scope, scope:Computed(function(use)
		return if use(state) then UDim2.new(1, 0, 0.5, 0) else UDim2.new(0.4, 0, 0.5, 0)
	end), 25, 1)

	local size = LobbyUISpring(scope, scope:Computed(function(use)
		return if use(state) then UDim2.new(0.75, 0, 1, 0) else UDim2.new(0, 0, 1, 0)
	end), 25, 1)

	local hasDescription = props.Description ~= nil

	local frame = scope:New("Frame")({
		Name = "Toggle",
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
					scope:New("UICorner")({}),

					scope:New("ImageButton")({
						Name = "Toggle",
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://2851928361",
						ImageColor3 = Color3.fromRGB(33, 33, 33),
						ImageTransparency = 1,
						Position = UDim2.fromScale(1, 0.5),
						ScaleType = Enum.ScaleType.Slice,
						Size = UDim2.fromScale(0.18, 1),
						SliceCenter = Rect.new(7, 7, 7, 7),

						[OnEvent("MouseButton1Click")] = function()
							if props.ButtonSound then
								props.ButtonSound:Play()
							end
							local flag = not peek(state)
							state:set(flag)
							if props.OnChanged then
								props.OnChanged(flag)
							end
						end,

						[Children] = {
							scope:New("Frame")({
								Name = "Back",
								AnchorPoint = Vector2.new(0, 0.5),
								BackgroundColor3 = Color3.new(1, 1, 1),
								BackgroundTransparency = 0.95,
								Position = UDim2.fromScale(0, 0.5),
								Size = UDim2.fromScale(1, 1),
								[Children] = {
									scope:New("UICorner")({ CornerRadius = UDim.new(0.17, 0) }),
								},
							}),

							scope:New("Frame")({
								Name = "Fill",
								AnchorPoint = Vector2.new(0, 0.5),
								BackgroundTransparency = 1,
								ClipsDescendants = true,
								Position = UDim2.fromScale(0, 0.5),
								Size = size,
								ZIndex = 2,
								[Children] = {
									scope:New("Frame")({
										Name = "Frame",
										BackgroundColor3 = Color3.fromRGB(255, 184, 84),
										Size = UDim2.fromScale(100, 1),
										[Children] = {
											scope:New("UICorner")({ CornerRadius = UDim.new(0.17, 0) }),
										},
									}),
								},
							}),

							scope:New("Frame")({
								Name = "Slide",
								AnchorPoint = Vector2.new(1, 0.5),
								BackgroundColor3 = Color3.new(1, 1, 1),
								Position = position,
								Size = UDim2.fromScale(0.4, 1),
								ZIndex = 3,
								[Children] = {
									scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
								},
							}),
						},
					}),

					scope:New("TextLabel")({
						Name = "Label",
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.01, 0),
						Size = UDim2.fromScale(0.8, 0.06),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Text = props.Text,
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),

					if hasDescription then scope:New("TextLabel")({
						Name = "DescriptionLabel",
						AnchorPoint = Vector2.new(0, 1),
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.01, 0.96),
						Size = UDim2.fromScale(0.8, 0.05),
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

	return frame, function(flag: boolean)
		state:set(flag)
	end
end