local StanceHipHeight = {}

StanceHipHeight.SteepNormalY = 0.82
StanceHipHeight.SlopeHipHeight = -1.25

function StanceHipHeight.target(p: number, p2: number?): number
	if p2 and p2 < StanceHipHeight.SteepNormalY then
		return math.max(p, StanceHipHeight.SlopeHipHeight)
	end
	return p
end

return StanceHipHeight