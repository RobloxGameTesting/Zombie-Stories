local function Format(value): string -- 2 equivalent calls inferred from this helper
	return string.format("%02i", value)
end

local function convertToMS(value: number)
	local v = (value - value % 60) / 60
	value -= v * 60
	local v2 = (v - v % 60) / 60
	v -= v2 * 60
	return Format(v) .. ":" .. Format(value) -- inferred equivalent call
end

return convertToMS