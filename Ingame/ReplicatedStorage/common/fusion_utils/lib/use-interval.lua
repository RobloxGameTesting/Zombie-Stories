local RunService = game:GetService("RunService")

local fusion = require("./types/fusion")
local useeventlistener = require(script.Parent["use-event-listener"])
local usethread = require(script.Parent["use-thread"])

local function useInterval(outerScope, state, callback, flag: boolean?)
	local outerScope2 = outerScope:innerScope()
	local peek = outerScope2.peek

	local innerScope
	local v = flag ~= nil and flag
	local sum = 0

	local fn
	fn = useeventlistener(outerScope2, RunService.Heartbeat, function(p)
		sum += p
		if typeof(peek(state)) ~= "number" then
			return fn()
		end

		if sum < peek(state) then
			return
		end

		sum = 0

		if innerScope then
			innerScope:doCleanup()
		end

		innerScope = outerScope2:innerScope()
		callback(innerScope)
	end)

	if v then
		innerScope = outerScope2:innerScope()
		usethread(outerScope2, callback, innerScope)
	end
end

return useInterval