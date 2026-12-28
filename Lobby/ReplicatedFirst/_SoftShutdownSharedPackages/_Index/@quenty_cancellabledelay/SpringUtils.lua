local loaded = require(script.Parent.loader).load(script)
local LinearValue = loaded("LinearValue")

local SpringUtils = {}

function SpringUtils.animating(data, maxDistance)
	maxDistance = maxDistance or 1e-6

	local position = data.Position
	local target = data.Target

	local v
	if type(target) == "number" then
		v = maxDistance < math.abs(data.Position - data.Target) or maxDistance < math.abs(data.Velocity)
	else
		local typeName = typeof(target)
		if typeName == "Vector3" or typeName == "Vector2" or LinearValue.isLinear(target) then
			v = maxDistance < (data.Position - data.Target).magnitude or maxDistance < data.Velocity.magnitude
		else
			error("Unknown type")
		end
	end

	if v then
		return true, position
	end

	return false, target
end

function SpringUtils.getVelocityAdjustment(velocity, dampen, speed)
	assert(velocity, "Bad velocity")
	assert(dampen, "Bad dampen")
	assert(speed, "Bad speed")

	return velocity * (2 * dampen / speed)
end

function SpringUtils.toLinearIfNeeded(value)
	if typeof(value) == "Color3" then
		return LinearValue.new(Color3.new, { value.r, value.g, value.b })
	elseif typeof(value) == "UDim2" then
		return LinearValue.new(UDim2.new, { value.X.Scale, value.X.Offset, value.Y.Scale, value.Y.Offset })
	elseif typeof(value) == "UDim" then
		return LinearValue.new(UDim.new, { value.scale, value.offset })
	end
	return value
end

function SpringUtils.fromLinearIfNeeded(object)
	if LinearValue.isLinear(object) then
		return object:ToBaseValue()
	end
	return object
end

return SpringUtils