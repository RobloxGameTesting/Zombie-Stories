-- 5 of 5 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local sRGB = {}

local function transform(channel: number): number -- 3 equivalent calls inferred from this helper
	if channel >= 0.04045 then
		return ((channel + 0.055) / 1.055) ^ 2.4
	end
	return channel / 12.92
end

local function inverse(channel: number): number -- 3 equivalent calls inferred from this helper
	if channel >= 0.0031308 then
		return channel ^ (5 / 12) * 1.055 - 0.055
	end
	return channel * 12.92
end

function sRGB.fromLinear(rgb: Color3): Color3
	return Color3.new(transform(rgb.R), transform(rgb.G), transform(rgb.B)) -- inferred equivalent call
end

function sRGB.toLinear(srgb: Color3): Color3
	return Color3.new(inverse(srgb.R), inverse(srgb.G), inverse(srgb.B)) -- inferred equivalent call
end

return sRGB