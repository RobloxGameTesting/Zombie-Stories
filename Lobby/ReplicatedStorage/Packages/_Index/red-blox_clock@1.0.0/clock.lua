local RunService = game:GetService("RunService")

return function(duration: number, callback)
	local elapsed = 0
	local duration2 = duration * 10

	local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt

		if elapsed > duration2 then
			elapsed = 0

			callback()
		elseif elapsed > duration then
			elapsed -= duration

			callback()
		end
	end)

	return function()
		heartbeatConnection:Disconnect()
	end
end