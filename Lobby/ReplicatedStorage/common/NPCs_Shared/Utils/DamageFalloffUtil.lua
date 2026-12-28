local DamageFalloffUtil = {}

local function Lerp(p, damage, t) -- 2 equivalent calls inferred from this helper
	return p * (1 - t) + damage * t
end

function DamageFalloffUtil.CalculateDamageAtDistance(p, amount: number)
	local damageAtDistance = p.Damage
	local damageDropoff = p.DamageDropoff
	if not damageDropoff then
		return damageAtDistance
	end

	for i, v in damageDropoff do
		if i == 1 and amount <= v.Distance then
			damageAtDistance = Lerp(damageAtDistance, v.Damage, amount / v.Distance) -- inferred equivalent call
			break
		elseif amount <= v.Distance or i == #damageDropoff then
			local entry = damageDropoff[i - 1]
			damageAtDistance = i == #damageDropoff and v.Distance < amount and v.Damage
				or Lerp(entry.Damage, v.Damage, (amount - entry.Distance) / (v.Distance - entry.Distance)) -- inferred equivalent call
			break
		end
	end

	return damageAtDistance
end

function DamageFalloffUtil.RescaleDropoff(items, p: number?, p2: number)
	if not items or not p or p == 0 then
		return items
	end

	local ratio = p2 / p
	local result = {}
	for k, item in items do
		result[k] = { Distance = item.Distance, Damage = item.Damage * ratio }
	end
	return result
end

return DamageFalloffUtil