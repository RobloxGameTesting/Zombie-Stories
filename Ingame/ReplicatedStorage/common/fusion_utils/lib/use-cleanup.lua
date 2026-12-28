local fusion = require("./types/fusion")

local function useCleanup(list, ...)
	for i = 1, select("#", ...) do
		table.insert(list, select(i, ...))
	end
	return ...
end

return useCleanup