local fusion = require("../types/fusion")

local function castToState(value)
	local metatable = getmetatable(value)
	if typeof(metatable) == "table" and metatable.type == "State" and typeof(metatable.kind) == "string" then
		return value
	end
	return nil
end

return castToState