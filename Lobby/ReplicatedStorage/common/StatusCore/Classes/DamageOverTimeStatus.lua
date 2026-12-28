local BaseStatus = require(script.Parent.BaseStatus)
local Types = require(script.Parent.Parent.Types)

local function addShare(shares, source, wepID: string?, weight: number)
	for _, share in shares do
		if share.Source == source and share.WepID == wepID then
			share.Weight += weight
			return
		end
	end
	table.insert(shares, { Source = source, WepID = wepID, Weight = weight })
end

local function rescaleShares(shares, potency: number) -- 1 equivalent call inferred from this helper
	local sum = 0
	for _, share in shares do
		sum += share.Weight
	end
	if sum > 0 and sum ~= potency then
		local ratio = potency / sum
		for _, share in shares do
			share.Weight *= ratio
		end
	end
end

local DamageOverTimeStatus = BaseStatus.extend("DamageOverTimeStatus")

local module
local flag = false

DamageOverTimeStatus.TickRate = 1
DamageOverTimeStatus.DamagePerPotency = 1
DamageOverTimeStatus.DamagePerTick = nil
DamageOverTimeStatus.TickOnApply = false
DamageOverTimeStatus.SimulateDamageNumbers = false

function DamageOverTimeStatus:_init(data, p, saved)
	BaseStatus._init(self, data, p, saved)

	self.TickRate = data.TickRate or self.TickRate
	self.DamagePerPotency = data.DamagePerPotency or self.DamagePerPotency
	self.DamagePerTick = data.DamagePerTick or self.DamagePerTick
	self._tickClock = if self.TickOnApply then self.TickRate else 0
	self._shares = {}
	addShare(self._shares, self.Source, self.WepID, self.Potency)
end

function DamageOverTimeStatus:Reapply(p)
	local potency = self.Potency
	local source, wepID = self.Source, self.WepID
	BaseStatus.Reapply(self, p)
	local weight = self.Potency - potency
	if weight > 0 then
		rescaleShares(self._shares, potency) -- inferred equivalent call
		addShare(self._shares, p.Source, p.WepID, weight)
	else
		self.Source = source
		self.WepID = wepID
	end
end

function DamageOverTimeStatus:GetTickDamage()
	return self.DamagePerTick or self.Potency * self.DamagePerPotency
end

function DamageOverTimeStatus:Tick(dt: number)
	local isServer = self._ctx.isServer
	if not isServer and not self.SimulateDamageNumbers then
		return
	end
	self._tickClock += dt
	while self._tickClock >= self.TickRate do
		self._tickClock -= self.TickRate
		if self._target:IsDead() then
			return
		end
		if isServer then
			local dealDamage = self:DealDamage(
				self:GetTickDamage(),
				{ shares = self._shares, simulated = self.SimulateDamageNumbers }
			)
			self:OnDamageTick(dealDamage)
		else
			self:_showTickNumber()
		end
	end
end

function DamageOverTimeStatus:_showTickNumber()
	if self._target:GetKind() ~= "NPC" or not (self.Potency > 0) then
		return
	end
	local attachment = self._target:GetAttachment()
	if not attachment then
		return
	end
	if not flag then
		flag = true
		local common = game.ReplicatedStorage.common
		local npcs_Shared = common:FindFirstChild("NPCs_Shared")
		local damageIndicator_Util = npcs_Shared and npcs_Shared.Utils:FindFirstChild("DamageIndicator_Util")
		module = damageIndicator_Util and require(damageIndicator_Util)
	end
	if not module then
		return
	end
	module.Init()
	module.Display(attachment, self:GetTickDamage(), { Color = self.Color, Icon = self.Icon })
end

function DamageOverTimeStatus:OnDamageTick(_: number) end

return DamageOverTimeStatus