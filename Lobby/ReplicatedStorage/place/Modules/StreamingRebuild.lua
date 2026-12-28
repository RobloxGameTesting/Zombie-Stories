local StreamingRebuild = {}

local function isStreamedInstance(instance): boolean
	return instance:IsA("BasePart") or instance:IsA("Model")
end

function StreamingRebuild.watch(instance, callback, callback2, value: number?)
	local fn = callback2 or isStreamedInstance
	local duration = value or 0.5
	local thread
	local lastTime = 0

	local function fire()
		thread = nil
		callback()
	end

	local function schedule(descendant)
		if not fn(descendant) then
			return
		end
		if thread then
			if os.clock() - lastTime >= 2 then
				return
			end
			task.cancel(thread)
		else
			lastTime = os.clock()
		end
		thread = task.delay(duration, fire)
	end

	local descendantAddedConnection = instance.DescendantAdded:Connect(schedule)
	local descendantRemovingConnection = instance.DescendantRemoving:Connect(schedule)
	return function()
		descendantAddedConnection:Disconnect()
		descendantRemovingConnection:Disconnect()
		if thread then
			task.cancel(thread)
			thread = nil
		end
	end
end

return StreamingRebuild