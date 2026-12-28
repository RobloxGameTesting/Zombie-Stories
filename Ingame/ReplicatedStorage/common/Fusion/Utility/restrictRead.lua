local parent = script.Parent.Parent
local logError = require(parent.Logging.logError)

local function restrictRead(p: string, value)
	local metatable = getmetatable(value)

	if metatable == nil then
		metatable = {}
		setmetatable(value, metatable)
	end

	function metatable:__index(key)
		logError("strictReadError", nil, tostring(key), p)
	end

	return value
end

return restrictRead