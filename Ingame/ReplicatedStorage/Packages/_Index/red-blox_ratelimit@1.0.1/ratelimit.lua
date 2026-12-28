return function(p: number, duration: number)
	assert(p > 0, "Limit must be greater than 0")

	local dict = {}
	local count = 0

	return function(key): boolean
		if key then
			local v = dict[key]

			if v == nil then
				v = 0

				task.delay(duration, function()
					dict[key] = nil
				end)
			end

			if v == p then
				return false
			end

			dict[key] = v + 1
		else
			if count == 0 then
				task.delay(duration, function()
					count = 0
				end)
			end

			if count == p then
				return false
			end

			count += 1
		end

		return true
	end
end