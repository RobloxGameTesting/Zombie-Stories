local name = script.Name

local TurkeyHuntSpeedBoost = {}
TurkeyHuntSpeedBoost.__index = TurkeyHuntSpeedBoost

function TurkeyHuntSpeedBoost.new(statusEffects)
	return setmetatable({
		_StatusEffects = statusEffects,
		SpeedMult = 0,
		Inactive = true,
		_TimeRemaining = nil,
	}, TurkeyHuntSpeedBoost)
end

function TurkeyHuntSpeedBoost:Apply(_, timeRemaining, speedMult)
	self.SpeedMult = speedMult or 0
	self.Inactive = self.SpeedMult == 0

	if self.Inactive or not timeRemaining or timeRemaining <= 0 then
		self._TimeRemaining = nil
	else
		self._TimeRemaining = timeRemaining
	end
end

function TurkeyHuntSpeedBoost:Update(dt)
	if self.Inactive or not self._TimeRemaining then
		return
	end

	self._TimeRemaining -= dt
	if self._TimeRemaining <= 0 then
		local statusEffects = self._StatusEffects
		if statusEffects then
			statusEffects:RemoveStatus(name)
		else
			self:Destroy()
		end
	end
end

function TurkeyHuntSpeedBoost:Destroy()
	self.SpeedMult = 0
	self.Inactive = true
	self._TimeRemaining = nil
end

return TurkeyHuntSpeedBoost