local finder = require("./utils/finder")
local fusion = require("./types/fusion")
local ripple = require("./types/ripple")
local lockvalue = require(script.Parent.utils["lock-value"])
local useeventlistener = require(script.Parent["use-event-listener"])

local RunService = game:GetService("RunService")

local function useMotion(scope, p)
	local result = finder.find(finder.libraries.ripple, "useMotion")
	local peek = scope.peek

	local motion = result.createMotion(p)
	local state = scope:Value(p)

	useeventlistener(scope, RunService.Heartbeat, function(p: number)
		local value = motion:step(p)
		if value ~= peek(state) then
			state:set(value)
		end
	end)

	return lockvalue(state), motion
end

return useMotion