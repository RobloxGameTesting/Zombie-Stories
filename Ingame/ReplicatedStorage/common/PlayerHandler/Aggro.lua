local Aggro = {}

Aggro.UNTARGETABLE = -1000

function Aggro.Set(self, key: string, value: number?)
	local v = rawget(self, "_AggroSources")
	if not v then
		v = {}
		rawset(self, "_AggroSources", v)
	end
	v[key] = value

	local aggro = 0
	for _, v2 in v do
		aggro += v2
	end
	self.Aggro = aggro
end

function Aggro.Get(p, key: string)
	local result = rawget(p, "_AggroSources")
	return result and result[key]
end

return Aggro