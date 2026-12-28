local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Theme = require("../Theme")
local Card = require(script.Parent.Card)

return function(props)
	local scope = props.scope
	local zIndex = props.ZIndex or Theme.ZIndex.Overlay
	local backgroundColor3 = props.BackgroundColor3 or Theme.Menu.Accent
	local children = {
		scope:New("TextLabel")({
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = props.Text,
			TextColor3 = props.TextColor3 or Theme.Menu.Text,
			Font = Theme.Menu.Fonts.Title,
			TextSize = props.TextSize or 12,
			ZIndex = zIndex + 1,
			[scope.Children] = if props.TextPaddingLeft
				then scope:New("UIPadding")({ PaddingLeft = UDim.new(0, props.TextPaddingLeft) })
				else nil,
		}),
	}

	for _, child in props.Children or {} do
		table.insert(children, child)
	end
	return Card({
		scope = scope,
		Name = props.Name or "Badge",
		Size = props.Size or UDim2.fromOffset(96, 20),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ZIndex = zIndex,
		Visible = props.Visible,
		Parent = props.Parent,
		BackgroundColor3 = backgroundColor3,
		BackgroundTransparency = 0.25,
		StrokeColor3 = props.StrokeColor3 or backgroundColor3,
		StrokeThickness = Theme.Stroke.Thin,
		Shade = false,
		Children = children,
	})
end