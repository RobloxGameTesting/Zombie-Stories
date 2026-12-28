local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local isServer = RunService:IsServer()

local MovementModifierStatus = require(script.Parent.MovementModifierStatus)
local SharedPool = require(script.Parent.Parent.Runtime.SharedPool)
local Types = require(script.Parent.Parent.Types)

local StagedStatus = MovementModifierStatus.extend("StagedStatus")

StagedStatus.Stages = {}
StagedStatus.SuspendEffect = nil
StagedStatus.DefaultPotency = 1
StagedStatus.ShowPotency = true
StagedStatus.ShowTimer = true

function StagedStatus.define(p: string, stages, data)
	local extended = StagedStatus.extend(p)
	local suspendEffect = data and data.SuspendEffect
	local spenders = data and data.Spenders
	local stageScaling = data and data.StageScaling
	local pool = data and data.Pool
	local follows = data and data.Follows

	local from = stages[#stages].From
	for _, stage in stages do
		if stage.Duration then
			from = stage.From
			break
		end
	end

	extended.Stages = stages
	extended.SuspendEffect = suspendEffect
	extended.Follows = follows
	extended.Followers = data and data.Followers

	extended.GainCeiling = if follows then math.huge else from
	extended.PotencyCeiling = if follows then math.huge else stages[#stages].From

	extended.DisplayName = stages[1].DisplayName
	extended.Icon = stages[1].Icon or ""
	extended.Description = stages[1].Description
	extended.Color = stages[1].Color

	function extended.stageAt(x: number)
		local stage = stages[1]
		for _, stage2 in stages do
			if stage2.From <= x then
				stage = stage2
			end
		end
		return stage
	end

	function extended.buff(p: number, key: string)
		local stage = extended.stageAt(p)
		local buff = stage.Buffs and stage.Buffs[key]
		if not buff then
			return 0
		end
		local difference = (stage.RampTo or stage.From) - stage.From
		local clamped = if difference > 0 then math.clamp((p - stage.From) / difference, 0, 1) else 0
		return buff[1] + (buff[2] - buff[1]) * clamped
	end

	function extended.locked(p: number, key: string): boolean
		local entry = extended.stageAt(p)[key]
		return entry ~= nil and entry <= p
	end

	function extended:suspended()
		local v = suspendEffect and self and rawget(self, "__statusContainer")
		return v ~= nil and v ~= false and v:Has(suspendEffect)
	end

	function extended:readAt(potency: number): number
		return if extended.suspended(self) then 0 else potency
	end

	function extended.stageIndex(p: number): number
		return table.find(stages, extended.stageAt(p)) or 1
	end

	function extended.scaled(value: number, key: string)
		local v = stageScaling and stageScaling[key]
		if not v then
			return 0
		end
		local sum = (v.Base or 0) + v.PerStage * (extended.stageIndex(value) - 1)
		return if v.Max then math.min(sum, v.Max) else sum
	end

	function extended.spendable(potency: number, key: string)
		local stage = extended.stageAt(potency)
		local spender = stage.Spenders and stage.Spenders[key] or spenders and spenders[key]
		if not spender or stage.Duration then
			return 0, nil
		end
		local max = math.max(spender.Keep or 0, stage.Floor or 0)
		local clamped = math.clamp(potency - max, 0, spender.Amount or math.huge)
		local foundTier
		for _, tier in spender.Tiers or {} do
			if clamped >= tier.At then
				foundTier = tier
			end
		end
		return clamped, foundTier
	end

	function extended:spend(p2: string)
		local v = self and rawget(self, "__statusContainer")
		local v2 = v and v:Get(p)
		if not isServer or not v2 or extended.suspended(self) then
			return 0, nil
		end
		local spendable, foundTier = extended.spendable(v2.Potency, p2)
		if spendable > 0 then
			v:AddPotency(p, -spendable)
		end
		return spendable, foundTier
	end

	function extended.pool()
		return if pool then SharedPool.get(pool.Name) else 0
	end

	function extended.feedPool(p: number)
		return if pool then SharedPool.add(pool.Name, p, pool.Max) else 0
	end

	function extended.drawPool(p: number)
		return if pool then SharedPool.spend(pool.Name, p) else 0
	end

	return extended
end

function StagedStatus:_isLocal(): boolean
	local target = self._target
	return not isServer and target:GetKind() == "Player" and target:GetEntity().Player == Players.LocalPlayer
end

function StagedStatus:_recompute()
	self.SpeedMult = self.buff(self.readAt(self._target:GetEntity(), self.Potency), "Speed")
	self:_refreshLocalWalkspeed()
end

function StagedStatus:RefreshView() end

function StagedStatus:_refresh()
	self:_recompute()
	if not self:_isLocal() then
		return
	end

	local viewStage = self.stageAt(self.readAt(self._target:GetEntity(), self.Potency))
	if viewStage ~= self._viewStage then
		self._viewStage = viewStage
		if viewStage.onClientEnter then
			viewStage.onClientEnter(self)
		end
	end
	self:RefreshView()
end

function StagedStatus:_sync()
	local current = self.stageAt(math.max(self.Potency, self._floor or 0))
	self._floor = math.max(self._floor or 0, current.Floor or 0)
	if current == self._current then
		return current, false
	end
	self._current = current
	if current.enter then
		current.enter(self)
	else
		self:_startTimer(current.Duration or 0)
	end
	return current, true
end

local function arm(object, current, p: number) -- 2 equivalent calls inferred from this helper
	if current.arm then
		current.arm(object, p)
	end
end

function StagedStatus:_suspendAt(p: number)
	local result = rawget(self._target:GetEntity(), "__statusContainer")
	if result and self.SuspendEffect then
		result:Apply({ Effect = self.SuspendEffect, Source = self.Source })
	end
	self._floor = 0
	self:_add(p - self.Potency)
end

function StagedStatus:_mirror(): boolean
	local result = rawget(self._target:GetEntity(), "__statusContainer")
	local v = result and result:Get(self.Follows)
	if not v then
		return false
	end
	if v.Potency ~= self.Potency then
		self:_add(v.Potency - self.Potency)
	end
	return true
end

function StagedStatus:_applyFollowers()
	local result = rawget(self._target:GetEntity(), "__statusContainer")
	for _, effect in self.Followers or {} do
		if result and not result:Has(effect) then
			result:Apply({ Effect = effect, Potency = self.Potency, Source = self.Source })
		end
	end
end

function StagedStatus:StackMode(mode): boolean
	if self.Follows then
		return false
	end
	if self._current and self._current.Duration or self.suspended(self._target:GetEntity()) then
		return false
	end
	self.Potency = math.clamp(self.Potency + (mode.Potency or 1), 0, self.GainCeiling)
	local current, v = self:_sync()
	if not v then
		arm(self, current, current.GraceDuration or 0) -- inferred equivalent call
	end
	return true
end

function StagedStatus:AddPotency(p: number)
	if p and p < 0 then
		p = math.min(0, math.max(p, (self._floor or 0) - self.Potency))
	elseif p and self.suspended(self._target:GetEntity()) then
		p = 0
	elseif p and (not self._current or not self._current.Duration) then
		p = math.max(0, math.min(p, self.GainCeiling - self.Potency))
	end
	MovementModifierStatus.AddPotency(self, p)
end

function StagedStatus:OnApply()
	if isServer then
		self:_recompute()
		self:_sync()
		self:_applyFollowers()
	else
		self:_refresh()
	end
end

function StagedStatus:OnReapply()
	self:_refresh()
end

function StagedStatus:OnPotencyChanged()
	self:_recompute()
	if isServer then
		local current, v = self:_sync()
		if not v then
			arm(self, current, self._TimeRemaining or current.GraceDuration or 0) -- inferred equivalent call
		end
	end
end

function StagedStatus:_add(p: number)
	local result = rawget(self._target:GetEntity(), "__statusContainer")
	if result then
		result:AddPotency(self.Name, p)
	else
		self:AddPotency(p)
	end
end

function StagedStatus:Tick(dt: number)
	local current = self._current
	if isServer and current and current.tick then
		current.tick(self, dt)
	end
end

function StagedStatus:Update(p: number): boolean
	local result = MovementModifierStatus.Update(self, p)
	if isServer and self.Follows then
		return not self:_mirror()
	end
	local current = self._current
	if not (isServer and result and current and current.onTimer) then
		return false
	end
	return current.onTimer(self) == true
end

return StagedStatus