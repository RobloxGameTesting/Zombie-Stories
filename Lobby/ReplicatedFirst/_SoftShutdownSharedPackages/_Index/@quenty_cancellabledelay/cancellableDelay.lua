local function cancellableDelay(timeoutInSeconds, func, ...)
	assert(type(timeoutInSeconds) == "number", "Bad timeoutInSeconds")
	assert(type(func) == "function", "Bad func")

	local args = table.pack(...)

	local thread
	task.spawn(function()
		thread = coroutine.running()
		task.wait(timeoutInSeconds)
		local previousArgs = args
		thread = nil
		args = nil
		func(table.unpack(previousArgs, 1, previousArgs.n))
	end)

	return function()
		if thread then
			coroutine.close(thread)
			thread = nil
			args = nil
		end
	end
end

return cancellableDelay