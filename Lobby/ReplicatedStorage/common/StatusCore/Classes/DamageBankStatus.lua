local BaseStatus = require(script.Parent.BaseStatus)
local Types = require(script.Parent.Parent.Types)

local Target = require(script.Parent.Parent.Runtime.Target)

local DamageBankStatus = BaseStatus.extend("DamageBankStatus")

DamageBankStatus.Tax = 0.2
DamageBankStatus.DefaultDuration = 0
DamageBankStatus.DefaultPotency = 0
DamageBankStatus.ShowTimer = false
DamageBankStatus.FlushInterval = 0.25

DamageBankStatus.StatModifiers = {
	DamageDealtMult = function(p)
		return 1 - p.Tax
	end,
}

function DamageBankStatus:StackMode(mode): boolean
	if mode.Withdraw then
		self.Potency = 0
	else
		self.Potency += mode.Deposit or 0
	end
	return true
end

function DamageBankStatus:_move(state)
	state.Effect = self.Name
	state.Source = self.Source
	state.WepID = self.WepID
	local result = rawget(self._target:GetEntity(), "__statusContainer")
	if result then
		result:Apply(state)
	else
		self:Reapply(state)
	end
end

function DamageBankStatus:Deposit(p: number)
	if not (p > 0) then
		return
	end
	self._pending = (self._pending or 0) + math.max(1, math.floor(p))
end

function DamageBankStatus:Flush()
	local pending = self._pending or 0
	if pending > 0 then
		self._pending = 0
		self:_move({ Deposit = pending })
	end
end

function DamageBankStatus:Tick(dt: number)
	if not self._pending then
		return
	end
	self._sinceFlush = (self._sinceFlush or 0) + dt
	if self._sinceFlush >= self.FlushInterval then
		self._sinceFlush = 0
		self:Flush()
	end
end

function DamageBankStatus:Snapshot()
	return { Potency = self.Potency + (self._pending or 0) }
end

function DamageBankStatus:Withdraw()
	self:Flush()
	local potency = self.Potency
	if potency > 0 then
		self:_move({ Withdraw = true })
	end
	return potency
end

function DamageBankStatus:Inflict(p, p2: number, wepID: string?)
	local target = Target.fromEntity(p)
	if not target or not p2 or p2 <= 0 then
		return 0
	end
	return target:DealStatusDamage(self.Source, p2, {
		statusName = self.Name,
		potency = self.Potency,
		wepID = wepID or self.WepID,
		ignoreArmor = true,
	})
end

function DamageBankStatus:OnDamageDealt(p: number)
	local tax = self.Tax
	if tax > 0 and tax < 1 then
		self:Deposit(p * tax / (1 - tax))
	end
end

return DamageBankStatus