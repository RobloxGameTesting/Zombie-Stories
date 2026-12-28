local Md = {}

local list = {
	{ "^[%c%s]*#+ .-\n[%c%s]*", "header" },
	{ "^[%c%s]*%.-\n%-%-%-\n[%c%s]*", "header" },

	{ "^[%c%s]*> .-\n\n[%c%s]*", "quote" },

	{ "^[%c%s]*```%w-\n.-```[%c%s]*", "code" },

	{ "^[%c%s]*%* .-\n[%c%s]*", "list" },
	{ "^[%c%s]*%d[%.)] .-\n[%c%s]*", "list" },

	{ "^[%c%s]*%-%-%-%-%-*\n?[%c%s]*", "ruler" },

	{ "^[%c%s]*[%w \t]+[%c%s]*", "text" },

	{ "^.", "text" },
}

function Md.scan(source: string)
	Md.finished = false

	local v = 1
	local len = #source

	return function()
		if v <= len then
			for _, item in ipairs(list) do
				local start, finish = string.find(source, item[1], v)
				if start then
					local text = string.sub(source, start, finish)
					v = finish + 1
					Md.finished = v > len

					return item[2], text
				end
			end
		end
	end
end

function Md.navigator()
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
			for k, v in Md.scan(self.Source) do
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

return Md