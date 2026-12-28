local PromptLayout = {}

PromptLayout.CENTER_Y = 0.75

PromptLayout.COMPLETE_SCALE = 1.5

function PromptLayout.lift(p: number, p2: number, p3: number): number
	if p <= 0 or p3 <= 0 then
		return 0
	end
	local v = p2 * PromptLayout.COMPLETE_SCALE / 2
	local product = p * (1 - PromptLayout.CENTER_Y - v)
	return math.max(0, math.ceil(p3 - product))
end

return PromptLayout