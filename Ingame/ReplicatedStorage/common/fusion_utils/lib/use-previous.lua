local fusion = require("./types/fusion")
local lockvalue = require(script.Parent.utils["lock-value"])

local function isSimilar(value, value2): boolean
	local typeName = typeof(value)
	local isTable = typeName == "table"
	local isUserdata = typeName == "userdata"

	if not isTable and not isUserdata then
		return value == value2 or value ~= value and value2 ~= value2
	elseif typeName == typeof(value2) and (isUserdata or table.isfrozen(value) or getmetatable(value) ~= nil) then
		return value == value2
	end
	return false
end

local function usePrevious(scope, state, callback)
	local peek = scope.peek

	local scopeState = scope:Value(nil)
	local fn = callback or isSimilar
	scope:Observer(state):onChange(function()
		local currentState = peek(state)
		local currentState2 = peek(scopeState)

		if not fn(currentState2, currentState) then
			scopeState:set(currentState)
		end
	end)

	return lockvalue(scopeState)
end

return usePrevious