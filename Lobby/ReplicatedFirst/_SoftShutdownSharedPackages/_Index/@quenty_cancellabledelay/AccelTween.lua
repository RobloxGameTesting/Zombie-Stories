local AccelTween = {}

function AccelTween.new(accel)
	return setmetatable({
		_accel = accel or 1,
		_t0 = 0,
		_y0 = 0,
		_a0 = 0,
		_t1 = 0,
		_y1 = 0,
		_a1 = 0,
	}, AccelTween)
end

function AccelTween:__index(key)
	if AccelTween[key] then
		return AccelTween[key]
	elseif key == "p" then
		local getstate = self:_getstate(tick())
		return getstate
	elseif key == "v" then
		local _, v = self:_getstate(tick())
		return v
	elseif key == "a" then
		return self._accel
	elseif key == "t" then
		return self._y1
	elseif key == "rtime" then
		local now = tick()
		return now < self._t1 and self._t1 - now or 0
	end
	error(("Bad index %q"):format(tostring(key)))
end

function AccelTween:__newindex(key, value)
	if key == "p" then
		self:_setstate(value, nil, nil, nil)
	elseif key == "v" then
		self:_setstate(nil, value, nil, nil)
	elseif key == "a" then
		self:_setstate(nil, nil, value, nil)
	elseif key == "t" then
		self:_setstate(nil, nil, nil, value)
	elseif key == "pt" then
		self:_setstate(value, 0, nil, value)
	else
		error(("Bad index %q"):format(tostring(key)))
	end
end

function AccelTween:_getstate(now)
	if now < (self._t0 + self._t1) / 2 then
		local elapsed = now - self._t0
		return self._y0 + elapsed * elapsed / 2 * self._a0, elapsed * self._a0
	elseif now < self._t1 then
		local elapsed = now - self._t1
		return self._y1 + elapsed * elapsed / 2 * self._a1, elapsed * self._a1
	end
	return self._y1, 0
end

function AccelTween:_setstate(p, p2, accel, p3)
	local now = tick()
	local y0, v = self:_getstate(now)
	y0 = p or y0
	v = p2 or v
	self._accel = accel or self._accel
	local y1 = p3 or self._y1

	if self._accel * self._accel < 1e-8 then
		self._t0 = 0
		self._y0 = y0
		self._a0 = 0
		self._t1 = math.huge
		self._y1 = y1
		self._a1 = 0
	else
		local flag = y0 > y1
		local flag2 = v < 0
		local flag3 = y1 > y0 - v * v / (2 * self._accel)
		local flag4 = y1 > y0 + v * v / (2 * self._accel)
		if flag and flag2 and flag3 or not flag and (flag2 or not flag2 and flag4) then
			self._a0 = self._accel
			self._t1 = now + ((2 * v * v + 4 * self._accel * (y1 - y0)) ^ 0.5 - v) / self._accel
		else
			self._a0 = -self._accel
			self._t1 = now + ((2 * v * v - 4 * self._accel * (y1 - y0)) ^ 0.5 + v) / self._accel
		end
		self._t0 = now - v / self._a0
		self._y0 = y0 - v * v / (2 * self._a0)
		self._y1 = y1
		self._a1 = -self._a0
	end
end

return AccelTween