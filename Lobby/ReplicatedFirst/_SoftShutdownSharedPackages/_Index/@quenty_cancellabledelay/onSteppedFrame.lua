local RunService = game:GetService("RunService")

return function(func)
	assert(type(func) == "function", "Bad func")

	local steppedConnection
	steppedConnection = RunService.Stepped:Connect(function()
		steppedConnection:Disconnect()
		func()
	end)

	return steppedConnection
end