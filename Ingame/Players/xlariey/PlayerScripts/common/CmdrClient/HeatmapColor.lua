local HeatmapColor = {}

function HeatmapColor.ForValue(p: number, p2: number, p3: number)
	local value = 1
	if p2 < p3 then
		value = (math.log(p + 1) - math.log(p2 + 1)) / (math.log(p3 + 1) - math.log(p2 + 1))
	end
	value = math.clamp(value, 0, 1)
	return Color3.fromHSV((1 - value) * 0.6667, 1, 1), 0.78 - value * 0.43
end

return HeatmapColor