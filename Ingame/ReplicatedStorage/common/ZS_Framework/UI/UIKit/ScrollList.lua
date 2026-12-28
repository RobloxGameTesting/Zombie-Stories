local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local Theme = require("../Theme")

return function(props)
	local scope = props.scope

	local value = scope:Value(Vector2.new(0, 0))
	local canvasPadding = props.CanvasPadding or 8
	local contentPadding = props.ContentPadding or Theme.Menu.StrokeThickness

	local fillDirection = props.FillDirection or Enum.FillDirection.Vertical

	local canvasSize = scope:Computed(function(use): UDim2
		local vector = use(value)
		local scale = if props.Scale == nil then 1 else use(props.Scale)
		if scale <= 0 then
			scale = 1
		end
		if fillDirection == Enum.FillDirection.Horizontal then
			return UDim2.fromOffset(vector.X / scale + canvasPadding + contentPadding * 2, 0)
		end
		return UDim2.fromOffset(0, vector.Y / scale + canvasPadding + contentPadding * 2)
	end)

	return scope:New("ScrollingFrame")({
		Name = props.Name or "ScrollList",
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder or 0,
		ZIndex = props.ZIndex or Theme.ZIndex.Content,
		Visible = props.Visible == nil or props.Visible,
		Parent = props.Parent,

		CanvasSize = canvasSize,
		ScrollingDirection = if fillDirection == Enum.FillDirection.Horizontal
			then Enum.ScrollingDirection.X
			else Enum.ScrollingDirection.Y,
		ScrollBarThickness = props.ScrollBarThickness or 4,
		ScrollBarImageColor3 = props.ScrollBarImageColor3 or Theme.Menu.Border,
		ScrollBarImageTransparency = 0.4,
		VerticalScrollBarInset = props.VerticalScrollBarInset,
		AutomaticCanvasSize = props.AutomaticCanvasSize,

		[scope.Children] = {
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, contentPadding),
				PaddingRight = UDim.new(0, contentPadding),
				PaddingTop = UDim.new(0, contentPadding),
				PaddingBottom = UDim.new(0, contentPadding),
			}),
			scope:New("UIListLayout")({
				FillDirection = fillDirection,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = props.Padding or UDim.new(0, 6),
				HorizontalAlignment = props.HorizontalAlignment or Enum.HorizontalAlignment.Center,
				VerticalAlignment = props.VerticalAlignment or Enum.VerticalAlignment.Top,

				[scope.Out("AbsoluteContentSize")] = value,
			}),
			props.Children,
		},
	})
end