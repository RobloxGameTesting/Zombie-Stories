local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Theme = require("../Theme")
local Card = require(script.Parent.Card)

return function(props)
	local scope = props.scope
	local style = props.Style or "Neutral"
	local function token(key) -- 3 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			return Theme.Menu.ActionStyles[use(style)][key]
		end)
	end
	return Card({
		scope = scope,
		Name = props.Name,
		Parent = props.Parent,
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Visible = props.Visible,
		ZIndex = props.ZIndex,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = props.BackgroundTransparency,
		GradientColor = token("Gradient"), -- inferred equivalent call
		StrokeColor3 = token("Border"), -- inferred equivalent call
		StrokeTransparency = props.StrokeTransparency,
		InteractionEnabled = props.Enabled,
		OnClick = props.OnClick,
		Children = {
			scope:New("TextLabel")({
				Name = "Label",
				Size = UDim2.new(1, -8, 1, -8),
				Position = UDim2.fromOffset(4, 4),
				BackgroundTransparency = 1,
				Text = props.Text or "",
				Font = Theme.Menu.Fonts.Button,
				TextColor3 = token("Text"), -- inferred equivalent call
				TextScaled = true,
				ZIndex = props.ZIndex or Theme.ZIndex.Content,
				[scope.Children] = { scope:New("UITextSizeConstraint")({ MaxTextSize = props.TextSize or 14 }) },
			}),
			props.Children,
		},
	})
end