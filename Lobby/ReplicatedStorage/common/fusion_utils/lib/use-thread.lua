local fusion = require("./types/fusion")

local function useThread(list, callback, ...): thread
	local thread = task.spawn(callback, ...)
	table.insert(list, function()
		task.cancel(thread)
	end)

	return thread
end

return useThread