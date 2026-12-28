local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local Theme = require("../Theme")

return function(props)
	local scope = props.scope

	local uiGradient
	if props.GradientColor then
		uiGradient = scope:New("UIGradient")({
			Color = props.GradientColor,
			Rotation = props.GradientRotation or 90,
		})
	end

	return scope:New("Frame")({
		Name = props.Name or "Panel",
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = props.BackgroundColor3 or Theme.Colors.FrameFill,
		BackgroundTransparency = props.BackgroundTransparency or Theme.Transparency.None,
		ZIndex = props.ZIndex or Theme.ZIndex.Content,
		LayoutOrder = props.LayoutOrder or 0,
		Visible = props.Visible == nil or props.Visible,
		Parent = props.Parent,

		[scope.Children] = {
			scope:New("UICorner")({
				CornerRadius = props.CornerRadius or UDim.new(0, Theme.Radius.Medium),
			}),
			scope:New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = props.StrokeColor3 or Theme.Colors.FrameBack,
				Thickness = props.StrokeThickness or Theme.Menu.StrokeThickness,
				Transparency = props.StrokeTransparency or 0,
			}),
			uiGradient,
			props.Children,
		},
	})
end