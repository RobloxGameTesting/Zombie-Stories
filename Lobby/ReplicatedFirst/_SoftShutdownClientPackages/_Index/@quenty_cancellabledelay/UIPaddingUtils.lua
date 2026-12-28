local UIPaddingUtils = {}

function UIPaddingUtils.fromUDim(value)
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingBottom = value
	uiPadding.PaddingTop = value
	uiPadding.PaddingLeft = value
	uiPadding.PaddingRight = value

	return uiPadding
end

function UIPaddingUtils.getTotalPadding(data): UDim2
	return UDim2.new(
		data.PaddingLeft + data.PaddingRight,
		data.PaddingBottom + data.PaddingTop
	)
end

function UIPaddingUtils.getTotalAbsolutePadding(path, vector): Vector2
	local totalPadding = UIPaddingUtils.getTotalPadding(path)
	return Vector2.new(
		totalPadding.X.Offset + totalPadding.X.Scale * vector.x,
		totalPadding.Y.Offset + totalPadding.Y.Scale * vector.Y
	)
end

function UIPaddingUtils.getHorizontalPadding(p)
	return p.PaddingLeft + p.PaddingRight
end

return UIPaddingUtils