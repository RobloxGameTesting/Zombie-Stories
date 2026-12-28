local parentModule = require(script.Parent)

local HitContext = {}
HitContext.__index = HitContext

function HitContext.new(options)
	return setmetatable({
		Weapon = options.Weapon,
		Config = options.Config,
		Target = options.Target,
		Model = options.Model,
		Source = options.Source,
		IsServer = options.IsServer,
		IsHeadshot = options.IsHeadshot,
		IsHeadArmor = options.IsHeadArmor,
		PriorHits = options.PriorHits,
		ThroughHeadArmor = options.ThroughHeadArmor,
		IsHeavy = options.IsHeavy,
		DamageMult = 1,
	}, HitContext)
end

function HitContext.IsHeadshot(data, key): boolean?
	if data.NoHeadshot then
		return false
	end
	local v = key ~= nil and data.UIDTable and data.UIDTable[key]
	if data.HeadshotBlocked or data.ArmorHPs and data.ArmorHPs[key] then
		return false
	elseif not v then
		return nil
	end
	return string.find(v.Name, "Head") ~= nil
end

function HitContext.IsHeadArmor(p, key): boolean
	local armorHP = key ~= nil and p.ArmorHPs and p.ArmorHPs[key]
	return if armorHP then string.find(armorHP[2], "Head") ~= nil else false
end

function HitContext:HasStatus(p: string)
	return parentModule.has(self.Target, p)
end

function HitContext:HasStatusFamily(p: string)
	return parentModule.hasFamily(self.Target, p)
end

function HitContext:GetStatusPotency(p: string)
	return parentModule.getPotency(self.Target, p)
end

function HitContext:GetStatusTimeLeft(key: string): number
	local result = parentModule.get(self.Target, key)
	return if result then math.max(0, result:TimeLeft()) else 0
end

function HitContext:GetFamilyPotency(p: string)
	return parentModule.getFamilyPotency(self.Target, p)
end

function HitContext:GetTargetHealthFraction()
	local target = self.Target
	if not target or type(target.HP) ~= "number" or type(target.MaxHP) ~= "number" or target.MaxHP <= 0 then
		return nil
	end
	return target.HP / target.MaxHP
end

function HitContext:IsTargetStunned(): boolean
	local target = self.Target
	if not target then
		return false
	end
	local stunEndsAt = target.StunEndsAt
	if not self.IsServer then
		return stunEndsAt ~= nil and workspace:GetServerTimeNow() < stunEndsAt
	elseif target.IsStunned == true then
		return true
	end
	local networkPing = if self.Source then math.min(self.Source:GetNetworkPing(), 0.2) else 0
	return stunEndsAt ~= nil and workspace:GetServerTimeNow() < stunEndsAt + networkPing
end

function HitContext:AddDamageMult(value: number?)
	self.DamageMult *= value or 1
end

function HitContext:ApplyStatus(effect: string, p)
	if not self.IsServer then
		return
	end
	local clone = if p then table.clone(p) else {}
	clone.Effect = effect

	clone.WepID = clone.WepID or self.Config and self.Config.WeaponId
	parentModule.applyProc(self.Source, self.Target, clone)
end

function HitContext:RemoveStatus(p: string)
	if not self.IsServer then
		return
	end
	parentModule.remove(self.Target, p)
end

function HitContext:AddStatusPotency(p: string, p2: number)
	if not self.IsServer then
		return
	end
	parentModule.addPotency(self.Target, p, p2)
end

function HitContext:Stun(p: number, value: number?)
	if not self.IsServer then
		return
	end
	local target = self.Target
	if not target or target.IsDead or target.CanBeStunned ~= true or type(target.Stun) ~= "function" then
		return
	end
	local now = os.clock()
	if target.HitStunImmuneUntil and now < target.HitStunImmuneUntil then
		return
	end

	if target.IsStunned and target.StunEndsAt and target.StunEndsAt - workspace:GetServerTimeNow() >= p then
		return
	end
	target.HitStunImmuneUntil = now + math.max(value or 0, p)
	target:Stun(p)
end

function HitContext:run()
	local config = self.Config
	if not config or not config.OnHit then
		return 1
	end
	local hitContext = HitContext.new(self)
	local success, result = pcall(config.OnHit, self.Weapon, self.Model, hitContext)
	if not success then
		warn(("[StatusCore] OnHit error on %s: %s"):format(tostring(config.WeaponName or "?"), tostring(result)))
		return 1
	end
	return hitContext.DamageMult
end

return HitContext