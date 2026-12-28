local fusion = require("./types/fusion")
local casttostate = require(script.Parent.utils["cast-to-state"])
local lockvalue = require(script.Parent.utils["lock-value"])

local function useAsync(object, p, callback)
	local outerScope = object:scoped()
	local peek = outerScope.peek

	local value = outerScope:Value(p)
	local byState = {}
	local innerScope

	local function become(p)
		return value:set(p)
	end

	local function clear()
		if innerScope then
			innerScope:doCleanup()
			innerScope = nil
		end
		if next(byState) ~= nil then
			for _, callback in pairs(byState) do
				pcall(callback)
			end
			table.clear(byState)
		end
		value:set(p)
	end

	local function process()
		clear()
		local function use(state)
			if not casttostate(state) then
				return state
			end

			byState[state] = outerScope:Observer(state):onChange(function()
				task.spawn(process)
			end)
			return peek(state)
		end

		innerScope = outerScope:innerScope()
		local success, result = xpcall(callback, debug.traceback, use, become, innerScope)
		if success then
			value:set(result)
		end

		warn(`[pretty-fusion-utils] useEventual processor thrown error during processing:\n{result}`)
		value:set(p)
	end

	return lockvalue(value)
end

return useAsync