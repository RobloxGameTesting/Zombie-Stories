local fusion = require("./types/fusion")

local function useCoroutine(list, callback, ...)
	local thread = callback
	if typeof(callback) == "function" then
		thread = coroutine.create(callback)
	end

	coroutine.resume(thread, ...)
	table.insert(list, function()
		if coroutine.status(thread) ~= "dead" then
			coroutine.close(thread)
		end
	end)

	return thread
end

return useCoroutine