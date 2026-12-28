-- 5 of 5 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local parseError = require(Package.Logging.parseError)

local class = {}
class.type = "Contextual"

local METATABLE = table.freeze({ __index = class })
local WEAK_KEYS_METATABLE = table.freeze({ __mode = "k" })

local function Contextual(defaultValue)
	return setmetatable({
		_valuesNow = setmetatable({}, WEAK_KEYS_METATABLE),
		_defaultValue = defaultValue,
	}, METATABLE)
end

function class:now()
	local thread = coroutine.running()
	local value = self._valuesNow[thread]
	if typeof(value) ~= "table" then
		return self._defaultValue
	end
	return value.value
end

function class:is(newValue)
	local methods = {}

	function methods.during(_, callback, ...)
		local thread = coroutine.running()
		local prevValue = self._valuesNow[thread]

		self._valuesNow[thread] = { value = newValue }
		local ok, value = xpcall(callback, parseError, ...)
		self._valuesNow[thread] = prevValue
		if not ok then
			External.logError("callbackError", value)
		end
		return value
	end

	return methods
end

table.freeze(class)
return Contextual