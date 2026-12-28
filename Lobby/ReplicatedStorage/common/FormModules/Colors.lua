local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)

local function getContrastColor(color): Color3
	local v = color.R * 255
	local v2 = color.G * 255
	local v3 = color.B * 255

	if v * 0.299 + v2 * 0.587 + v3 * 0.114 > 186 then
		return black
	end
	return white
end

return {
	White = white,
	Black = black,
	LightGray = Color3.fromRGB(224, 224, 224),
	MediumGray = Color3.fromRGB(113, 117, 121),
	DarkGray = Color3.fromRGB(95, 99, 104),
	DefaultTheme = Color3.fromRGB(103, 58, 183),
	GetContrastColor = getContrastColor,
}