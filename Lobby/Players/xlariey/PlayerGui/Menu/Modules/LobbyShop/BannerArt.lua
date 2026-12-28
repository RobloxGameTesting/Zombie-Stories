local BannerArt = {}

BannerArt.FadeEdge = 0.14

function BannerArt.Layout(vector, data)
	local x, y = vector.X, vector.Y
	local aspect = data.Aspect or 16 / 9
	if x <= 0 or y <= 0 or aspect <= 0 then
		return { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, 0), Faded = false }
	end
	local v = math.max(x, y * aspect)
	local ratio = v / aspect
	local minVisibleHeight = data.MinVisibleHeight
	local faded = false
	if minVisibleHeight and minVisibleHeight > y / ratio then
		ratio = y / minVisibleHeight
		v = ratio * aspect
		faded = v < x
	end
	local v2
	if data.FocusTop then
		v2 = math.clamp(-data.FocusTop * ratio, math.min(0, y - ratio), 0)
	else
		v2 = (y - ratio) / 2
	end
	local v3 = (x - v) / 2
	return {
		Size = UDim2.fromScale(v / x, ratio / y),
		Position = UDim2.fromScale(v3 / x, v2 / y),
		Faded = faded,
	}
end

return BannerArt