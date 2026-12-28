local Types = require(script.Parent.Parent.Types)

local StackMode = {}

function StackMode:Standard(p): boolean
	local potency = p.Potency or self.Potency
	local duration = p.Duration or self.Duration
	if potency >= self.Potency and self:TimeLeft() <= duration then
		self.Potency = math.max(self.Potency, potency)
		self:Refresh(duration)
		return true
	end
	return false
end

function StackMode:Refresh(duration): boolean
	self.Potency = math.max(self.Potency, duration.Potency or self.Potency)
	self:Refresh(duration.Duration or self.Duration)
	return true
end

function StackMode:Stack(p): boolean
	local potencyCeiling = self.PotencyCeiling or math.huge
	self.Potency = math.clamp(self.Potency + (p.Potency or 1), 0, potencyCeiling)
	self:Refresh(p.Duration or self.Duration)
	return true
end

function StackMode:Extend(p): boolean
	local potency = math.max(self.Potency, p.Potency or self.Potency)
	local duration = p.Duration or 0
	local flag = self:TimeLeft() < duration
	local v = potency > self.Potency or flag
	self.Potency = potency
	if flag then
		self:Refresh(duration)
	end
	return v
end

function StackMode.Ignore(): boolean
	return false
end

StackMode.Default = StackMode.Standard

function StackMode.resolve(value)
	if type(value) == "function" then
		return value
	elseif type(value) == "string" and StackMode[value] then
		return StackMode[value]
	end
	return StackMode.Default
end

return StackMode