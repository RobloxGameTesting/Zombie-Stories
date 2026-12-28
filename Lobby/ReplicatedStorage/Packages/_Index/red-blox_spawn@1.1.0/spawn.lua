local list = {}

local function RunCallback(callback, p, ...)
	callback(...)
	table.insert(list, p)
end

local function Yielder()
	while true do
		RunCallback(coroutine.yield())
	end
end

return function(callback, ...)
	local thread

	if #list > 0 then
		thread = list[#list]
		list[#list] = nil
	else
		thread = coroutine.create(Yielder)
		coroutine.resume(thread)
	end

	task.spawn(thread, callback, thread, ...)
end