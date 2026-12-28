local Oklab = {}

function Oklab.to(color: Color3): Vector3
	local sum = color.R * 0.4122214708 + color.G * 0.5363325363 + color.B * 0.0514459929
	local sum2 = color.R * 0.2119034982 + color.G * 0.6806995451 + color.B * 0.1073969566
	local sum3 = color.R * 0.0883024619 + color.G * 0.2817188376 + color.B * 0.6299787005

	local v = sum ^ (1 / 3)
	local v2 = sum2 ^ (1 / 3)
	local v3 = sum3 ^ (1 / 3)

	return Vector3.new(
		v * 0.2104542553 + v2 * 0.793617785 - v3 * 0.0040720468,
		v * 1.9779984951 - v2 * 2.428592205 + v3 * 0.4505937099,
		v * 0.0259040371 + v2 * 0.7827717662 - v3 * 0.808675766
	)
end

function Oklab.from(vector: Vector3, flag: boolean?): Color3
	local sum = vector.X + vector.Y * 0.3963377774 + vector.Z * 0.2158037573
	local difference = vector.X - vector.Y * 0.1055613458 - vector.Z * 0.0638541728
	local difference2 = vector.X - vector.Y * 0.0894841775 - vector.Z * 1.291485548

	local v = sum ^ 3
	local v2 = difference ^ 3
	local v3 = difference2 ^ 3

	local r = v * 4.0767416621 - v2 * 3.3077115913 + v3 * 0.2309699292
	local g = v * -1.2684380046 + v2 * 2.6097574011 - v3 * 0.3413193965
	local b = v * -0.0041960863 - v2 * 0.7034186147 + v3 * 1.707614701

	if not flag then
		r = math.clamp(r, 0, 1)
		g = math.clamp(g, 0, 1)
		b = math.clamp(b, 0, 1)
	end

	return Color3.new(r, g, b)
end

return Oklab