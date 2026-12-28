local thread

local function passer(callback, ...)
	local previousThread = thread
	thread = nil
	callback(...)
	thread = previousThread
end

local function yielder()
	while true do
		passer(coroutine.yield())
	end
end

return function(callback, ...)
	if thread == nil then
		thread = coroutine.create(yielder)
		coroutine.resume(thread)
	end
	task.spawn(thread, callback, ...)
end