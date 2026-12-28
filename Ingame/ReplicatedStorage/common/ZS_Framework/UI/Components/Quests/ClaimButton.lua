local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local GenericButton = require("../GenericButton")

return function(props)
	local scope = props.scope:innerScope()

	return GenericButton({
		OnClick = props.OnClaim,

		Size = props.Size,
		Position = props.Position or UDim2.new(0, 0, 0, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Children = {
			scope:New("TextLabel")({
				Text = scope:Computed(function(use): string
					local isClaimed = use(props.IsClaimed)
					local isCompleted = use(props.IsCompleted)

					if isClaimed then
						return "CLAIMED"
					elseif isCompleted then
						return "CLAIM"
					end
					return "IN PROGRESS"
				end),

				Size = UDim2.new(0.9, 0, 0.9, 0),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				TextScaled = true,
				TextColor3 = Color3.new(1, 1, 1),
				Font = Enum.Font.GothamBold,
			}),
			scope:New("UIStroke")({
				Thickness = props.StrokeSize,
				Color = props.StrokeColor,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			scope:New("UICorner")({ CornerRadius = props.CornerRadius }),
		},
		BackgroundTransparency = 0.75,

		scope = scope,
	})
end