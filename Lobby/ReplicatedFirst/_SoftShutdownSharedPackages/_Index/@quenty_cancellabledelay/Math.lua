local Math = {}

function Math.map(p: number, p2: number, p3: number, p4: number, p5: number): number
	if p3 == p2 then
		error("Range of zero")
	end

	return (p - p2) * (p5 - p4) / (p3 - p2) + p4
end

function Math.lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function Math.lawOfCosines(p: number, p2: number, p3: number): number?
	local ratio = (p * p + p2 * p2 - p3 * p3) / (p * 2 * p2)
	local angle = math.acos(ratio)
	if angle ~= angle then
		return nil
	end
	return angle
end

function Math.round(number: number, p: number?): number
	if p then
		return math.floor(number / p + 0.5) * p
	end
	return math.floor(number + 0.5)
end

function Math.roundUp(p: number, p2: number): number
	return math.ceil(p / p2) * p2
end

function Math.roundDown(p: number, p2: number): number
	return math.floor(p / p2) * p2
end

return Math