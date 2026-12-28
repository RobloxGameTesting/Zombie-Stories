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
	local state = scope:Value(true)

	local rotation = LobbyUISpring(scope, scope:Computed(function(use)
		return if use(state) then 0 else -90
	end), 25, 1)

	return scope:New("Frame")({
		Name = "Header",
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 1,
		Size = UDim2.fromScale(1, 0.09),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,

		[Children] = {
			scope:New("TextButton")({
				Name = "Frame",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 184, 84),
				BackgroundTransparency = 0.8,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.99, 0.85),
				Text = "",

				[OnEvent("MouseButton1Click")] = function()
					if props.ButtonSound then
						props.ButtonSound:Play()
					end
					state:set(not peek(state))
				end,

				[Children] = {
					scope:New("UICorner")({}),

					scope:New("TextLabel")({
						Name = "Label",
						AnchorPoint = Vector2.new(0, 0.5),
						BackgroundTransparency = 1,
						FontFace = font,
						Position = UDim2.fromScale(0.05, 0.5),
						Size = UDim2.fromScale(0.8, 0.9),
						Text = props.Text,
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),

					scope:New("ImageLabel")({
						Name = "Arrow",
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://3926305904",
						ImageColor3 = Color3.fromRGB(255, 184, 84),
						ImageRectOffset = Vector2.new(404, 284),
						ImageRectSize = Vector2.new(36, 36),
						Position = UDim2.fromScale(0.97, 0.5),
						Size = UDim2.fromScale(0.06, 0.06),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Rotation = rotation,
					}),
				},
			}),
		},
	}), state
end