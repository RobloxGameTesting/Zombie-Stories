local EncoderUtil = {}

function EncoderUtil.EncodePositioningData(vector: Vector3)
	local x = math.clamp(vector.X, -327.68, 326.68)
	local v = math.clamp(vector.Y, -327.68, 326.68)
	local z = math.clamp(vector.Z, -327.68, 326.68)

	x = math.floor(x * 100 + 0.5)
	v = math.floor(v * 100 + 0.5)
	z = math.floor(z * 100 + 0.5)

	if x < -32768 or v < -32768 or z < -32768 then error("OUT OF BOUNDS") end
	if x > 32767 or v > 32767 or z > 32767 then error("OUT OF BOUNDS") end

	return Vector3int16.new(x, v, z)
end

function EncoderUtil.DecodePositioningData(vector)
	local v = vector.X / 100
	local v2 = vector.Y / 100
	local v3 = vector.Z / 100

	return v, v2, v3
end

return EncoderUtil