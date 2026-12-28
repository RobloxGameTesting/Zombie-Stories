-- 3 of 6 functions are the same as in Nevermore 2023-10 (Quenty/NevermoreEngine, MIT) and take their names from there; others: new, __newindex, _positionVelocity

local Spring = {}

function Spring.new(value: number?, clock)
	local v = value or 0
	clock = clock or tick
	return setmetatable({
		_clock = clock,
		_time0 = clock(),
		_position0 = v,
		_velocity0 = 0 * v,
		_target = v,
		_damper = 1,
		_speed = 1,
	}, Spring)
end

function Spring:Impulse(amount)
	self.Velocity += amount
end

function Spring:TimeSkip(delta)
	local now = self._clock()
	self._position0, self._velocity0 = self:_positionVelocity(now + delta)

	self._time0 = now
end

function Spring:__index(index)
	if Spring[index] then
		return Spring[index]
	elseif index == "Value" or index == "Position" or index == "p" then
		local position = self:_positionVelocity(self._clock())
		return position
	elseif index == "Velocity" or index == "v" then
		local _, velocity = self:_positionVelocity(self._clock())
		return velocity
	elseif index == "Target" or index == "t" then
		return self._target
	elseif index == "Damper" or index == "d" then
		return self._damper
	elseif index == "Speed" or index == "s" then
		return self._speed
	elseif index == "Clock" then
		return self._clock
	end
	error(("%q is not a valid member of Spring"):format(tostring(index)), 2)
end

function Spring:__newindex(key, value)
	local time0 = self._clock()

	if key == "Value" or key == "Position" or key == "p" then
		local _, velocity0 = self:_positionVelocity(time0)
		self._position0 = value
		self._velocity0 = velocity0
		self._time0 = time0
	elseif key == "Velocity" or key == "v" then
		self._position0 = self:_positionVelocity(time0)

		self._velocity0 = value
		self._time0 = time0
	elseif key == "Target" or key == "t" then
		self._position0, self._velocity0 = self:_positionVelocity(time0)

		self._target = value
		self._time0 = time0
	elseif key == "Damper" or key == "d" then
		self._position0, self._velocity0 = self:_positionVelocity(time0)

		self._damper = math.clamp(value, 0, 1)
		self._time0 = time0
	elseif key == "Speed" or key == "s" then
		self._position0, self._velocity0 = self:_positionVelocity(time0)

		self._speed = if value < 0 then 0 else value
		self._time0 = time0
	elseif key == "Clock" then
		self._position0, self._velocity0 = self:_positionVelocity(time0)

		self._clock = value
		self._time0 = value()
	else
		error(("%q is not a valid member of Spring"):format(tostring(key)), 2)
	end
end

function Spring:_positionVelocity(p)
	local position0 = self._position0
	local velocity0 = self._velocity0
	local target = self._target
	local damper = self._damper
	local speed = self._speed

	if speed == 0 then
		return position0, velocity0
	end

	local product = speed * (p - self._time0)
	local product2 = damper * damper
	local v, v2, v3

	if product2 < 1 then
		v = math.sqrt(1 - product2)
		local ratio = math.exp(-damper * product) / v
		v3 = ratio * math.cos(v * product)
		v2 = ratio * math.sin(v * product)
	elseif product2 == 1 then
		v = 1
		local ratio = math.exp(-damper * product) / v
		v3 = ratio
		v2 = ratio * product
	else
		v = math.sqrt(product2 - 1)
		local ratio = math.exp((-damper + v) * product) / (2 * v)
		local ratio2 = math.exp((-damper - v) * product) / (2 * v)
		v3 = ratio + ratio2
		v2 = ratio - ratio2
	end

	local sum = v * v3 + damper * v2
	local remaining = 1 - (v * v3 + damper * v2)
	local ratio = v2 / speed

	local product3 = -speed * v2
	local product4 = speed * v2
	local difference = v * v3 - damper * v2

	return
		sum * position0 + remaining * target + ratio * velocity0,
		product3 * position0 + product4 * target + difference * velocity0
end

return Spring