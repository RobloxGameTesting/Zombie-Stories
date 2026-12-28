local RunService = game:GetService("RunService")

return function(p, p2)
	local bindableEvent = Instance.new("BindableEvent")
	local cframe = p.CFrame
	local renderSteppedConnection
	local startTime = os.clock()
	local randomValue = math.random(-5, 5)
	local randomValue2 = math.random(-5, 5)
	renderSteppedConnection = RunService.RenderStepped:Connect(function(_)
		local elapsed = os.clock() - startTime

		local y = -elapsed ^ 3 * 35 + 8 * elapsed

		local cframe2 = CFrame.new(0, y, elapsed)
		local worldCFrame = cframe2:ToWorldSpace(cframe)
		p.CFrame = worldCFrame * CFrame.Angles(elapsed * randomValue, -elapsed * randomValue2, 0)
		if elapsed >= 2 or not p2.Parent then
			if bindableEvent then
				bindableEvent:Fire()
				bindableEvent:Destroy()
				bindableEvent = nil
			end
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end
			cframe = nil
		end
	end)
	return bindableEvent.Event
end