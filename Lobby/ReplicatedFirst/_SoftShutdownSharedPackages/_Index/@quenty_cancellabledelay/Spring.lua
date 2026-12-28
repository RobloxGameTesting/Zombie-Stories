-- 6 of 6 functions are the same as in Nevermore 2023-10 (Quenty/NevermoreEngine, MIT) and take their names from there

local Spring = {}

function Spring.new(initial, clock)
	local target = initial or 0
	clock = clock or os.clock
	return setmetatable({
		_clock = clock,
		_time0 = clock(),
		_position0 = target,
		_velocity0 = 0 * target,
		_target = target,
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

function Spring:__newindex(index, value)
	local now = self._clock()

	if index == "Value" or index == "Position" or index == "p" then
		local _, velocity = self:_positionVelocity(now)
		self._position0 = value
		self._velocity0 = velocity
		self._time0 = now
	elseif index == "Velocity" or index == "v" then
		self._position0 = self:_positionVelocity(now)

		self._velocity0 = value
		self._time0 = now
	elseif index == "Target" or index == "t" then
		self._position0, self._velocity0 = self:_positionVelocity(now)

		self._target = value
		self._time0 = now
	elseif index == "Damper" or index == "d" then
		self._position0, self._velocity0 = self:_positionVelocity(now)

		self._damper = value
		self._time0 = now
	elseif index == "Speed" or index == "s" then
		self._position0, self._velocity0 = self:_positionVelocity(now)

		self._speed = if value < 0 then 0 else value
		self._time0 = now
	elseif index == "Clock" then
		self._position0, self._velocity0 = self:_positionVelocity(now)

		self._clock = value
		self._time0 = value()
	else
		error(("%q is not a valid member of Spring"):format(tostring(index)), 2)
	end
end

function Spring:_positionVelocity(now)
	local p0 = self._position0
	local v0 = self._velocity0
	local p1 = self._target
	local damper = self._damper
	local speed = self._speed

	local t = speed * (now - self._time0)
	local d2 = damper * damper
	local h, si, co

	if d2 < 1 then
		h = math.sqrt(1 - d2)
		local ep = math.exp(-damper * t) / h
		co = ep * math.cos(h * t)
		si = ep * math.sin(h * t)
	elseif d2 == 1 then
		h = 1
		local ep = math.exp(-damper * t) / h
		co = ep
		si = ep * t
	else
		h = math.sqrt(d2 - 1)
		local u = math.exp((-damper + h) * t) / (2 * h)
		local v = math.exp((-damper - h) * t) / (2 * h)
		co = u + v
		si = u - v
	end

	local a0 = h * co + damper * si
	local a1 = 1 - (h * co + damper * si)
	local a2 = si / speed

	local b0 = -speed * si
	local b1 = speed * si
	local b2 = h * co - damper * si

	return a0 * p0 + a1 * p1 + a2 * v0, b0 * p0 + b1 * p1 + b2 * v0
end

return Spring