local v, v2, currentBindableEvent
local endTime = 0

return function(remoteFunction, kind)
	if kind == "framework" and v2 then
		return v2
	end
	if not v then
		if currentBindableEvent then
			currentBindableEvent.Event:Wait()
		elseif os.clock() >= endTime then
			local bindableEvent = Instance.new("BindableEvent")
			currentBindableEvent = bindableEvent
			local success, result = pcall(remoteFunction.InvokeServer, remoteFunction, "GetData")
			if success and type(result) == "table" and type(result.Settings) == "table" then
				local settings = result.Settings
				v = result
				v2 = { Settings = { MblEdit = settings.MblEdit, MblPresets = settings.MblPresets } }
			else
				endTime = os.clock() + 1
			end
			currentBindableEvent = nil
			bindableEvent:Fire()
			task.defer(function()
				bindableEvent:Destroy()
			end)
		end
	end
	if kind == "framework" then
		return v2
	end
	local v3 = v
	v = nil
	return v3
end