local UserInputService = game:GetService("UserInputService")

local fusion = require("./types/fusion")
local lockvalue = require(script.Parent.utils["lock-value"])

local function useMouse(scope, callback)
	local peek = scope.peek
	local state = scope:Value(UserInputService:GetMouseLocation())

	table.insert(
		scope,
		UserInputService.InputBegan:Connect(function(input)
			local isMouseMovement = input.UserInputType == Enum.UserInputType.MouseMovement
			local isTouch = input.UserInputType == Enum.UserInputType.Touch
			if isMouseMovement or isTouch then
				state:set(UserInputService:GetMouseLocation())
			end
		end)
	)

	if callback then
		scope:Observer(state):onBind(function()
			callback(peek(state))
		end)
	end

	return lockvalue(state)
end

return useMouse