local Util = {}

function Util:lerp(p, p2, t)
	return p * (1 - t) + p2 * t
end

function Util:rotateAround(vector, vector_2, p, p2, p3): Vector3
	local v = math.atan2(vector.Z, vector.X)

	local v2 = math.atan2(vector_2.Z, vector_2.X)

	local v3 = v2 - v

	v3 = (v3 + math.pi) % (2 * math.pi) - math.pi

	local angle = v + v3 * p2 * p3

	angle = (angle + 2 * math.pi) % (2 * math.pi)

	local x = p * math.cos(angle)
	local z = p * math.sin(angle)

	return Vector3.new(x, 0, z)
end

return Util