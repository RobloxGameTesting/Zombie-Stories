local Janitor = require(game.ReplicatedStorage.common.Janitor)
local StackMode = require(script.Parent.Parent.Runtime.StackMode)
local Types = require(script.Parent.Parent.Types)

local BaseStatus = {}
BaseStatus.__index = BaseStatus
BaseStatus.ClassName = "BaseStatus"

BaseStatus.DefaultDuration = 0
BaseStatus.DefaultPotency = 1
BaseStatus.PotencyCeiling = math.huge
BaseStatus.StackMode = "Standard"

BaseStatus.Family = nil

BaseStatus.Tags = nil

BaseStatus.DisplayName = nil
BaseStatus.Icon = nil
BaseStatus.Description = nil
BaseStatus.Color = nil
BaseStatus.ShowPotency = true
BaseStatus.ShowTimer = true
BaseStatus.CountIsTimer = false
BaseStatus.HideStatus = false

function BaseStatus:_init(data, target, ctx)
	self._target = target
	self._ctx = ctx
	self._janitor = Janitor.new()

	self.Name = data.Effect or self.ClassName
	self.Source = data.Source
	self.WepID = data.WepID
	self.Potency = math.clamp(data.Potency or self.DefaultPotency, 0, self.PotencyCeiling)
	self.Duration = data.Duration or self.DefaultDuration
	self._stack = StackMode.resolve(data.StackMode or self.StackMode)

	self:_startTimer(self.Duration)
end

function BaseStatus:_startTimer(p: number?)
	if p and p > 0 then
		self.Duration = p
		self._TimeRemaining = p
		self.Expiry = self._ctx.now() + p
	else
		self._TimeRemaining = nil
		self.Expiry = nil
	end
end

function BaseStatus:Refresh(p: number?)
	self:_startTimer(p or self.Duration)
end

function BaseStatus:TimeLeft()
	return self._TimeRemaining or math.huge
end

function BaseStatus:GetFamily()
	return self.Family or self.ClassName
end

function BaseStatus.HasTag(p, key: string): boolean
	local tags = p.Tags
	return tags ~= nil and tags[key] == true
end

function BaseStatus:IsExpired(): boolean
	return self._TimeRemaining ~= nil and self._TimeRemaining <= 0
end

function BaseStatus:Reapply(state)
	state = table.clone(state)
	if state.Potency ~= nil then
		state.Potency = math.clamp(state.Potency, 0, self.PotencyCeiling)
	end
	local stack = self._stack(self, state)
	self.Potency = math.clamp(self.Potency, 0, self.PotencyCeiling)
	if stack == false then
		return
	end

	self.Source = state.Source
	self.WepID = state.WepID
	self:OnReapply(state)
end

function BaseStatus:AdoptReplicated(p)
	self.Potency = p.potency or self.Potency
	self.Expiry = p.expiry
	self._TimeRemaining = p.expiry and math.max(0, p.expiry - self._ctx.now()) or nil
end

function BaseStatus:Update(p: number): boolean
	local v = if self._TimeRemaining ~= nil then math.min(p, math.max(0, self._TimeRemaining)) else p
	local tick = self.Tick
	if tick and v > 0 then
		tick(self, v)
	end
	if self._TimeRemaining then
		self._TimeRemaining -= p
		if self._TimeRemaining <= 0 then
			return true
		end
	end
	return false
end

function BaseStatus:DealDamage(p: number, options)
	if not p or p <= 0 then
		return 0
	end
	local options2 = options or {}
	return self._target:DealStatusDamage(self.Source, p, {
		statusName = self.Name,
		potency = self.Potency,
		wepID = options2.wepID or self.WepID,
		shares = options2.shares,
		simulated = options2.simulated,
		isHeadshot = options2.isHeadshot,
		ignoreArmor = options2.ignoreArmor == nil or options2.ignoreArmor,
		meta = options2.meta,
	})
end

function BaseStatus:Heal(p: number)
	if not p or p <= 0 then
		return 0
	end
	return self._target:HealFromStatus(self.Source, p, { statusName = self.Name })
end

function BaseStatus:AddPotency(p: number)
	if not p or p == 0 then
		return
	end
	self.Potency = math.clamp(self.Potency + p, 0, self.PotencyCeiling)
	self:OnPotencyChanged()
end

function BaseStatus:OnApply(_) end
function BaseStatus:OnReapply(_) end
function BaseStatus:OnPotencyChanged() end
function BaseStatus:OnExpire() end

function BaseStatus:AddCleanup(p, p2)
	return self._janitor:Add(p, p2)
end

function BaseStatus:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self:OnExpire()
	self._janitor:Destroy()
end

function BaseStatus:Serialize()
	return {
		potency = self.Potency,
		expiry = self.Expiry,
	}
end

function BaseStatus:Snapshot()
	return { Potency = self.Potency }
end

local function makeClass(BaseStatus, className: string)
	local self = setmetatable({}, { __index = BaseStatus })
	self.__index = self
	self.ClassName = className

	function self.new(p, p2, p3)
		local self2 = setmetatable({}, self)
		self2:_init(p, p2, p3)
		return self2
	end

	function self.extend(className: string)
		return makeClass(self, className)
	end

	return self
end

function BaseStatus.extend(className: string)
	return makeClass(BaseStatus, className)
end

return BaseStatus