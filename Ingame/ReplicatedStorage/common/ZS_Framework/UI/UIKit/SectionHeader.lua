local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)
local OnEvent, peek = Fusion.OnEvent, Fusion.peek

local Theme = require("../Theme")

return function(props)
	local scope = props.scope
	local zIndex = props.ZIndex or Theme.ZIndex.Content
	local state = scope:Value(true)

	local rotation = LobbyUISpring(
		scope,
		scope:Computed(function(use)
			return if use(state) then 0 else -90
		end),
		25,
		1
	)

	return scope:New("Frame")({
		Name = props.Name or "SectionHeader",
		Size = props.Size or UDim2.new(1, 0, 0, 30),
		LayoutOrder = props.LayoutOrder or 0,
		Visible = props.Visible == nil or props.Visible,
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		[scope.Children] = {
			scope:New("TextButton")({
				Name = "Frame",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.99, 0.88),
				BackgroundColor3 = Theme.Menu.Accent,
				BackgroundTransparency = Theme.Menu.SectionHeaderTransparency,
				Text = "",
				AutoButtonColor = false,
				ZIndex = zIndex,
				[OnEvent("Activated")] = function()
					if props.ButtonSound then
						props.ButtonSound:Play()
					end
					state:set(not peek(state))
				end,

				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = Theme.Menu.CornerScale }),
					scope:New("TextLabel")({
						Name = "Label",
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.fromScale(0.05, 0.5),
						Size = UDim2.fromScale(0.78, 0.75),
						BackgroundTransparency = 1,
						Text = props.Text,
						Font = Theme.Menu.Fonts.Header,
						TextColor3 = Theme.Menu.Text,
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = zIndex + 1,
					}),
					scope:New("ImageLabel")({
						Name = "Chevron",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.fromScale(0.96, 0.5),
						Size = UDim2.fromScale(0.06, 0.06),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						BackgroundTransparency = 1,
						Image = "rbxassetid://3926305904",
						ImageColor3 = Theme.Menu.Accent,
						ImageRectOffset = Vector2.new(404, 284),
						ImageRectSize = Vector2.new(36, 36),
						Rotation = rotation,
						ZIndex = zIndex + 1,
					}),
				},
			}),
		},
	}), state
end