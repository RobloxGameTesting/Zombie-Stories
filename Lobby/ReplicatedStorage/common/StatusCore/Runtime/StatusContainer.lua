local Signal = require(game.ReplicatedStorage.common.Signal)
local Types = require(script.Parent.Parent.Types)

local StatusContainer = {}
StatusContainer.__index = StatusContainer

function StatusContainer.new(target, ctx)
	local self = setmetatable({
		_target = target,
		_ctx = ctx,
		_effects = {},
		_count = 0,

		Changed = Signal.new(),
	}, StatusContainer)

	local diedSignal = target.GetDiedSignal and target:GetDiedSignal()
	if diedSignal and diedSignal.Connect then
		self._diedConn = diedSignal:Connect(function()
			self:Clear()
		end)
	end

	return self
end

function StatusContainer:_restamp(effect)
	if self._pausedAt and effect.Expiry and effect._TimeRemaining then
		effect.Expiry = self._ctx.now() + effect._TimeRemaining
	end
end

function StatusContainer:_notify(p, p2: string, effect)
	self.Changed:Fire(p, p2, effect)
end

function StatusContainer:Get(key: string)
	return self._effects[key]
end

function StatusContainer:Has(key: string): boolean
	return self._effects[key] ~= nil
end

function StatusContainer:GetPotency(key: string)
	local effect = self._effects[key]
	return effect and effect.Potency or 0
end

function StatusContainer:GetAll()
	return self._effects
end

function StatusContainer:GetEffectMap()
	return self._effects
end

function StatusContainer:IsEmpty(): boolean
	return self._count == 0
end

function StatusContainer:GetFamily(p: string)
	local effects = {}
	for _, effect in self._effects do
		if effect:GetFamily() == p then
			table.insert(effects, effect)
		end
	end
	return effects
end

function StatusContainer:HasFamily(p: string): boolean
	for _, effect in self._effects do
		if effect:GetFamily() == p then
			return true
		end
	end
	return false
end

function StatusContainer:GetFamilyPotency(p: string)
	local familyPotency = 0
	for _, effect in self._effects do
		if effect:GetFamily() == p then
			familyPotency += effect.Potency
		end
	end
	return familyPotency
end

function StatusContainer:GetByTag(tag: string)
	local effects = {}
	for _, effect in self._effects do
		if effect:HasTag(tag) then
			table.insert(effects, effect)
		end
	end
	return effects
end

function StatusContainer:Apply(p)
	local effect = p.Effect
	if not effect then
		warn("[StatusCore] Apply called without spec.Effect")
		return nil
	end

	local effect2 = self._effects[effect]
	if effect2 then
		effect2:Reapply(p)
		self:_restamp(effect2)
		if self._ctx.isServer and self._ctx.replicate then
			self._ctx.replicate("Apply", effect, effect2, self._target)
		end
		self:_notify("Update", effect, effect2)
		return effect2
	end

	local result = self._ctx.registry.get(effect)
	if not result then
		warn(("[StatusCore] unknown status effect %q"):format(tostring(effect)))
		return nil
	end

	local effect3 = result.new(p, self._target, self._ctx)
	self._effects[effect] = effect3
	self._count += 1
	effect3:OnApply(p)

	if self._ctx.isServer and self._ctx.replicate then
		self._ctx.replicate("Apply", effect, effect3, self._target)
	end
	self:_notify("Apply", effect, effect3)
	return effect3
end

function StatusContainer:Remove(key: string)
	local effect = self._effects[key]
	if not effect then
		return
	end
	self._effects[key] = nil
	self._count -= 1
	effect:Destroy()

	if self._ctx.isServer and self._ctx.replicate then
		self._ctx.replicate("Remove", key, nil, self._target)
	end
	self:_notify("Remove", key, effect)
end

function StatusContainer:AddPotency(key: string, p: number)
	local effect = self._effects[key]
	if not effect then
		return
	end
	effect:AddPotency(p)
	if effect.Potency <= 0 then
		self:Remove(key)
		return
	end
	self:_restamp(effect)
	if self._ctx.isServer and self._ctx.replicate then
		self._ctx.replicate("Apply", key, effect, self._target)
	end
	self:_notify("Update", key, effect)
end

function StatusContainer:SetPaused(paused: boolean)
	if paused == (self._pausedAt ~= nil) then
		return
	end
	if paused then
		self._pausedAt = self._ctx.now()
		return
	end
	self._pausedAt = nil
	local now = self._ctx.now()
	for _, effect in self._effects do
		if effect.Expiry and effect._TimeRemaining then
			effect.Expiry = now + effect._TimeRemaining
		end
	end
end

function StatusContainer:Update(p: number)
	if self._count == 0 or self._pausedAt then
		return
	end

	local list = table.create(self._count)
	for k in self._effects do
		list[#list + 1] = k
	end
	for _, item in list do
		local effect = self._effects[item]
		if effect and effect:Update(p) then
			self:Remove(item)
		end
	end
end

function StatusContainer:Clear()
	for k in self._effects do
		self:Remove(k)
	end
end

function StatusContainer:Snapshot(items)
	local snapshots = {}
	for _, item in items do
		local effect = self._effects[item]
		local snapshot = effect and effect:Snapshot()
		if snapshot then
			snapshots[item] = snapshot
		end
	end
	return snapshots
end

function StatusContainer:RestoreFrom(items, byEffect)
	self:Clear()
	for effect, item in items do
		local clone = if byEffect and byEffect[effect] then table.clone(byEffect[effect]) else { Effect = effect }
		clone.Effect = effect
		clone.Potency = item.Potency
		self:Apply(clone)
	end
end

function StatusContainer:Destroy()
	if self._diedConn then
		self._diedConn:Disconnect()
		self._diedConn = nil
	end

	for k, effect in self._effects do
		self._effects[k] = nil
		effect:Destroy()
	end
	self._count = 0
	self.Changed:DisconnectAll()
end

function StatusContainer:ApplyReplicated(kind, effect: string, p)
	if kind == "Remove" then
		local effect2 = self._effects[effect]
		if effect2 then
			self._effects[effect] = nil
			self._count -= 1
			effect2:Destroy()
			self:_notify("Remove", effect, effect2)
		end
		return
	end

	local effect2 = self._effects[effect]
	if effect2 then
		effect2:AdoptReplicated(p)
		effect2:OnReapply(p)
		self:_notify("Update", effect, effect2)
		return
	end

	local result = self._ctx.registry.get(effect)
	if not result then
		return
	end
	local v = { Effect = effect, Potency = p.potency }
	local effect3 = result.new(v, self._target, self._ctx)
	effect3:AdoptReplicated(p)
	self._effects[effect] = effect3
	self._count += 1
	effect3:OnApply(v)
	self:_notify("Apply", effect, effect3)
end

return StatusContainer