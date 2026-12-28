local HitContextUtil = {}

function HitContextUtil.WithContext(p, p2, p3)
	local predictionId = tonumber(p2)
	if not predictionId or predictionId < 1 or predictionId > 2147483647 or predictionId % 1 ~= 0 then
		predictionId = nil
	end
	local roundedDistance = tonumber(p3)
	if
		not roundedDistance
		or roundedDistance < 0
		or roundedDistance ~= roundedDistance
		or roundedDistance == math.huge
	then
		roundedDistance = nil
	end
	local clone = table.clone(p)
	clone.HitContext = { PredictionId = predictionId, RoundedDistance = roundedDistance }
	return clone
end

return HitContextUtil