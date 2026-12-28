local QualityTierPolicy = {}
QualityTierPolicy.__index = QualityTierPolicy

function QualityTierPolicy.new()
	return setmetatable({
		tier = "High",
		uptime = 0,
		active = 0,
		settle = 0,
		bad = 0,
		good = 0,
		pressure = 0,
		relief = 0,
		severe = false,
		recovery = {},
		promoted = {},
	}, QualityTierPolicy)
end

function QualityTierPolicy:Resolve(request, flag)
	if self.request ~= request then
		local flag2 = self.request == nil
		self.request = request
		self.tier = if request ~= "Auto" then request else flag and "Low" or "High"
		self.bad = 0
		self.good = 0
		self.settle = if flag2 then 0 else 5
		self.pressure, self.relief, self.severe = 0, 0, false
		table.clear(self.recovery)
		table.clear(self.promoted)
	end
	return self.tier
end

function QualityTierPolicy:Pause()
	self.pressure, self.relief, self.bad, self.good = 0, 0, 0, 0
end

function QualityTierPolicy:Sample(request, p, y, p2: number, flag, p3)
	self:Resolve(request, p)
	if not flag or p2 <= 0 or p2 ~= p2 or p2 > 1.5 then
		self:Pause()
		return self.tier
	end
	local uptime = self.uptime
	self.uptime += p2
	if request ~= "Auto" then
		return self.tier
	end
	self.active += p2
	for k, v in self.promoted do
		if self.active - v >= 60 then
			self.promoted[k], self.recovery[k] = nil, nil
		end
	end
	y = p3 or y
	self.pressure = if y < 20 then self.pressure + p2 else 0
	self.relief = if y >= 28 then self.relief + p2 else 0
	if self.pressure >= 2 then
		self.severe = true
	elseif self.relief >= 5 then
		self.severe = false
	end
	local tier = self.tier
	if self.pressure >= 2 then
		self.tier = "Low"
	elseif uptime < 10 then
		return tier
	elseif self.settle > 0 then
		self.settle -= p2
		return tier
	else
		local v = if tier == "High" then 50 elseif tier == "Medium" then 40 else 0
		local v2 = if tier == "Low" then 55 elseif tier == "Medium" then 57 else math.huge
		self.bad = if y < v then self.bad + 1 else 0
		self.good = if y >= v2 then self.good + p2 else 0
		if self.bad >= 3 then
			self.tier = tier == "High" and "Medium" or "Low"
		elseif self.good >= (self.recovery[tier] or (if tier == "Low" then 20 else 30)) then
			self.promoted[tier] = self.active
			self.tier = tier == "Low" and "Medium" or "High"
		end
	end
	if self.tier ~= tier then
		for tier2 in self.promoted do
			if tier2 == self.tier or self.tier == "Low" and tier2 == "Medium" then
				self.recovery[tier2] = math.min(480, 2 * (self.recovery[tier2] or 60))
				self.promoted[tier2] = nil
			end
		end
		self.good, self.bad, self.settle = 0, 0, 5
	end
	return self.tier
end

return QualityTierPolicy