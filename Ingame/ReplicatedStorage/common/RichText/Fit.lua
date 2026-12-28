local TextPlusAdapter = require(script.Parent.TextPlusAdapter)
local Layout = require(script.Parent.Layout)
local Fit = {}
function Fit.Compute(p, data, vector, p2, callback)
	local function atSize(textSize)
		local clone = table.clone(data)
		clone.TextSize = textSize

		clone.LinePixels = math.max(textSize * clone.LineHeight, textSize + 3)
		local measured = TextPlusAdapter.Measure(p, clone, p2, callback)
		if not measured or not callback() then
			return nil
		end
		local computed = Layout.Compute(
			measured, vector.X, vector.Y, clone.LinePixels, clone.XAlignment, clone.YAlignment
		)
		return { Items = measured, Layout = computed, Style = clone }
	end
	if not data.TextScaled then
		return atSize(data.TextSize)
	end
	local minTextSize = math.ceil(data.MinTextSize)
	local maxTextSize = math.floor(data.MaxTextSize)
	local v
	while minTextSize <= maxTextSize do
		local midpoint = math.floor((minTextSize + maxTextSize) / 2)
		local result = atSize(midpoint)
		if not result then
			return nil
		end
		if result.Layout.Width <= vector.X and result.Layout.Height <= vector.Y then
			v = result
			minTextSize = midpoint + 1
		else
			maxTextSize = midpoint - 1
		end
	end

	return v or atSize(data.MinTextSize)
end
return table.freeze(Fit)