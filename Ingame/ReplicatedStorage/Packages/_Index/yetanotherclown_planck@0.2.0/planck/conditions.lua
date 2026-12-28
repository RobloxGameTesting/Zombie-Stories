local utils = require(script.Parent.utils)
local getConnectFunction = utils.getConnectFunction

local function timePassed(duration: number)
	local startTime

	return function(): boolean
		if startTime == nil or os.clock() - startTime >= duration then
			startTime = os.clock()
			return true
		end

		return false
	end
end

local function runOnce()
	local flag = false

	return function(): boolean
		if not flag then
			flag = true
			return true
		end

		return false
	end
end

local values = {}

local function cleanupCondition(callback)
	local value = values[callback]
	if value then
		value()
		values[callback] = nil
	end
end

local function onEvent(a, b)
	local connectFunction = getConnectFunction(a, b)
	assert(connectFunction, "Event passed to .onEvent is not valid")

	local flag = false
	local args = {}

	local result

	local function disconnect()
		if not result then
			return
		end

		utils.disconnectEvent(result)
		result = nil
	end

	local function callback(...)
		flag = true
		table.insert(args, { ... })
	end

	result = connectFunction(callback)

	local function hasNewEvent(): boolean
		if flag then
			flag = false
			return true
		end

		table.clear(args)
		return false
	end

	local function collectEvents()
		local count = 0
		return function()
			count += 1

			local list = table.remove(args, 1)

			if list then
				return count, table.unpack(list)
			end

			return nil
		end
	end

	local function getDisconnectFn()
		return disconnect
	end

	values[hasNewEvent] = disconnect

	return hasNewEvent, collectEvents, getDisconnectFn
end

local function isNot(callback, ...)
	return function(): boolean
		return not callback()
	end
end

return {
	timePassed = timePassed,
	runOnce = runOnce,
	onEvent = onEvent,
	isNot = isNot,
	cleanupCondition = cleanupCondition,
}