local HolsterVisibility = {}

function HolsterVisibility.EdgePenalty(value: number, p, p2, p3): number
	local clamped = math.max(1, p * p2 * p3)
	return math.min(1, math.abs(value) / clamped) ^ 2 * 5
end

function HolsterVisibility.Classify(value: number, value2: number, p: number, p2, p3): number
	if p < -5 then
		return 2
	end
	local product = math.max(0, p) * p2
	local product2 = product * p3

	if p > 0 and math.abs(value) <= product2 + 1 and math.abs(value2) <= product + 1 then
		return 0
	end
	if math.abs(value) <= product2 * 1.2 + 5 and math.abs(value2) <= product * 1.2 + 5 then
		return 1
	end
	return 2
end

return HolsterVisibility