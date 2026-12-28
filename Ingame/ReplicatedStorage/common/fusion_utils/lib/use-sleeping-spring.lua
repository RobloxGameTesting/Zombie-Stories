local fusion = require("./types/fusion")
local LockValue = require("./utils/lock-value")

local function useSleepingSpring(outerScope, state, value: number?, value2: number?)
	local peek = outerScope.peek

	if typeof(state) ~= "table" or state.type ~= "State" then
		return LockValue(outerScope:Value(state))
	end

	local outerScopeState = outerScope:Value(peek(state))
	local currentScope
	local v
	local flag = false
	local thread

	local function sleep() -- 1 equivalent call inferred from this helper
		local scope = currentScope
		if scope == nil then
			return
		end
		currentScope, v = nil, nil
		outerScopeState:set(peek(state))
		outerScope.doCleanup(scope)
	end

	local function poll()
		thread = nil
		if currentScope == nil then
			return
		end
		if flag then
			flag = false
			thread = task.delay(0.25, poll)
		else
			sleep() -- inferred equivalent call
		end
	end

	local function wake()
		if currentScope ~= nil then
			return
		end
		local scope = outerScope:innerScope()

		local value3 = scope:Value(peek(outerScopeState))
		local state = scope:Spring(value3, value or 10, value2 or 1)
		scope:Observer(state):onChange(function()
			flag = true
			outerScopeState:set(peek(state))
		end)
		currentScope = scope
		v = value3
	end

	outerScope:Observer(state):onChange(function()
		wake()

		flag = true
		v:set(peek(state))
		if thread == nil then
			thread = task.delay(0.25, poll)
		end
	end)

	table.insert(outerScope, function()
		if thread ~= nil then
			task.cancel(thread)
			thread = nil
		end
	end)

	return LockValue(outerScopeState)
end

return useSleepingSpring