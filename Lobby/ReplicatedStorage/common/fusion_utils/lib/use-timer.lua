local RunService = game:GetService("RunService")

local fusion = require("./types/fusion")
local useeventlistener = require(script.Parent["use-event-listener"])

local function useTimer(scope, value: number?)
	local state = scope:Value(value or 0)
	local flag = true

	useeventlistener(scope, RunService.Heartbeat, function(x: number)
		if flag then
			state:set(scope.peek(state) + x)
		end
	end)

	local self = ({})
	setmetatable(self, { __index = state })

	function self:start()
		flag = true
	end

	function self:stop()
		flag = false
	end

	function self:reset(flag: boolean?)
		state:set(flag and value or 0)
	end

	return self
end

return useTimer