local WeaponEffectBudget = {}
WeaponEffectBudget.__index = WeaponEffectBudget

local caps = {
	High = { weapon = 4500, global = 18000 },
	Medium = { weapon = 1500, global = 6000 },
}
WeaponEffectBudget.Caps = caps

local function level(list, p)
	local clone = table.clone(list)
	table.sort(clone)
	local v = p
	for i, v2 in clone do
		local v3 = #clone - i + 1
		if v < v2 * v3 then
			return v / v3
		end
		v -= v2
	end
	return math.huge
end
WeaponEffectBudget.Level = level

function WeaponEffectBudget.Capture(items)
	local state = { rates = {}, steadies = {}, steady = 0, scale = 1 }
	for emitter, item in items do
		if item and emitter:IsA("ParticleEmitter") and emitter.Rate > 0 then
			local steady = emitter.Rate * (emitter.Lifetime.Min + emitter.Lifetime.Max) / 2
			state.rates[emitter] = emitter.Rate
			state.steadies[emitter] = steady
			state.steady += steady
		end
	end
	return state
end

local function apply(state, scale)
	if state.scale == scale then
		return
	end
	if state.scale < 1 and scale < 1 and math.abs(state.scale - scale) <= 0.1 * state.scale then
		return
	end
	local result = math.huge
	if scale < 1 then
		local steadies = {}
		for _, steady in state.steadies do
			table.insert(steadies, steady)
		end
		result = level(steadies, state.steady * scale)
	end
	for emitter, rate in state.rates do
		if emitter.Parent then
			local steady = state.steadies[emitter]
			emitter.Rate = if steady > result then rate * result / steady else rate
		end
	end
	state.scale = scale
end

function WeaponEffectBudget.SetLocalPressure(state, localPressure)
	apply(state, if localPressure and state.steady > caps.High.weapon then caps.High.weapon / state.steady else 1)
end

function WeaponEffectBudget.new()
	return setmetatable({ active = {}, dirty = true }, WeaponEffectBudget)
end

function WeaponEffectBudget:SetDistance(state, p)
	if self.active[state] == p then
		return
	end
	self.active[state] = p
	self.dirty = true
	if p == nil then
		apply(state, 1)
	end
end

function WeaponEffectBudget:Update(tier, mode)
	if not self.dirty and self.tier == tier and self.mode == mode then
		return self.status
	end
	self.dirty = false
	self.tier = tier
	self.mode = mode

	local caps2
	if type(mode) == "number" then
		caps2 = { weapon = mode, global = mode * 4 }
	elseif tier == "High" then
		caps2 = caps.High
	else
		caps2 = caps.Medium
	end
	local list = {}
	local authored = 0
	local weapons = 0
	for k, v in self.active do
		local remaining = 1 - math.clamp((v - 15) / 30, 0, 1) * 0.6
		k.capped = math.min(k.steady, caps2.weapon * remaining)
		table.insert(list, k.capped)
		authored += k.steady
		weapons += 1
	end
	local level2 = level(list, caps2.global)
	local allowed = 0
	for k in self.active do
		local v = if mode == "uncapped" then k.steady else math.min(k.capped, level2)
		apply(k, if k.steady > 0 then v / k.steady else 1)
		allowed += v
	end
	self.status = { weapons = weapons, authored = authored, allowed = allowed, caps = caps2, mode = mode }
	return self.status
end

return WeaponEffectBudget