local KillTarget = { FRACTION_NUM = 9, FRACTION_DEN = 10 }

function KillTarget.Allowance(x: number): number
	return math.floor(x * (KillTarget.FRACTION_DEN - KillTarget.FRACTION_NUM) / KillTarget.FRACTION_DEN)
end

function KillTarget.Required(p: number)
	return p - KillTarget.Allowance(p)
end

function KillTarget.Remaining(p: number, p2: number, p3: number): number
	return math.max(p + p2 - KillTarget.Allowance(p3), 0)
end

function KillTarget.IsMet(p: number, p2: number, p3: number, value: number?): boolean
	return p2 == 0 and (value or 0) == 0 and KillTarget.Remaining(p, p2, p3) == 0
end

return KillTarget