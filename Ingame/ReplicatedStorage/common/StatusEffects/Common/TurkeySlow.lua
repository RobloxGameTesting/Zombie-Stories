local TurkeySlow = {}
TurkeySlow.__index = TurkeySlow

function TurkeySlow.new()
	return setmetatable({
		SpeedMult = 0,
		Inactive = true,
	}, TurkeySlow)
end

function TurkeySlow:Apply(_, speedMult)
	speedMult = speedMult or 0
	self.SpeedMult = speedMult
	self.Inactive = speedMult == 0
end

function TurkeySlow:Destroy()
	self.SpeedMult = 0
	self.Inactive = true
end

return TurkeySlow