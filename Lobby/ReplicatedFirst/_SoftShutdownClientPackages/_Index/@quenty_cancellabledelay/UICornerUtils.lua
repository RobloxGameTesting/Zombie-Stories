local UICornerUtils = {}

function UICornerUtils.fromScale(scale, parent)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(scale, 0)
	uiCorner.Parent = parent
	return uiCorner
end

function UICornerUtils.fromOffset(offset, parent)
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, offset)
	uiCorner.Parent = parent
	return uiCorner
end

function UICornerUtils.clampPositionToFrame(vector, vector_2, radius, point)
	assert(radius > 0, "Bad radius")
	assert(point, "Bad point")

	local x, y = point.x, point.y

	local x2, y2 = vector.x, vector.y
	local x3, y3 = vector_2.x, vector_2.y

	local min = x2 + radius
	local max = x2 + x3 - radius

	local min2 = y2 + radius
	local max2 = y2 + y3 - radius

	local x4 = if min < max then math.clamp(x, min, max) else min

	local y4 = if min2 < max2 then math.clamp(y, min2, max2) else min2

	local vector2 = Vector2.new(x4, y4)

	local difference = point - vector2
	if difference.magnitude == 0 then
		return nil, nil
	end

	local unit = difference.unit
	return vector2 + unit * radius, unit
end

return UICornerUtils