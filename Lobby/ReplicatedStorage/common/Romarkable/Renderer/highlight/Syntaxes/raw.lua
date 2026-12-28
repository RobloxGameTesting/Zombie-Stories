local Raw = {}

function Raw.scan(source: string)
	local flag = false
	return function()
		if not flag then
			flag = true
			return "raw", source
		end
	end
end

function Raw.navigator()
	local v = {
		Source = "",
		TokenCache = table.create(50),
		_RealIndex = 0,
		_UserIndex = 0,
		_ScanThread = nil,
	}

	function v:Destroy()
		self.Source = nil
		self._RealIndex = nil
		self._UserIndex = nil
		self.TokenCache = nil
		self._ScanThread = nil
	end

	function v:SetSource(source)
		self.Source = source

		self._RealIndex = 0
		self._UserIndex = 0
		table.clear(self.TokenCache)

		self._ScanThread = coroutine.create(function()
			for k, v in Raw.scan(self.Source) do
				self._RealIndex += 1
				self.TokenCache[self._RealIndex] = { k, v }
				coroutine.yield(k, v)
			end
		end)
	end

	function v.Next()
		v._UserIndex += 1

		if v._RealIndex >= v._UserIndex then
			return table.unpack(v.TokenCache[v._UserIndex])
		end
		if coroutine.status(v._ScanThread) == "dead" then
			return
		end
		local success, result, v2 = coroutine.resume(v._ScanThread)
		if success and result then
			return result, v2
		end
	end

	function v.Peek(x)
		local sum = v._UserIndex + x

		if sum <= v._RealIndex then
			if sum > 0 then
				return table.unpack(v.TokenCache[sum])
			end

			return
		end

		if coroutine.status(v._ScanThread) == "dead" then
			return
		end
		local count = sum - v._RealIndex

		local result, v2
		for _ = 1, count do
			local success
			success, result, v2 = coroutine.resume(v._ScanThread)
			if not success and not result then
				break
			end
		end

		return result, v2
	end

	return v
end

return Raw