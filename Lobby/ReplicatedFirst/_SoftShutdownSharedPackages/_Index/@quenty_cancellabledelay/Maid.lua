-- 6 of 7 functions are the same as in Nevermore 2020-08 (Quenty/NevermoreEngine, MIT) and take their names from there; others: __newindex

local Maid = {}
Maid.ClassName = "Maid"

function Maid.new()
	return setmetatable({ _tasks = {} }, Maid)
end

function Maid.isMaid(value): boolean
	return type(value) == "table" and value.ClassName == "Maid"
end

function Maid:__index(index)
	if Maid[index] then
		return Maid[index]
	end
	return self._tasks[index]
end

function Maid:__newindex(key, value)
	if Maid[key] ~= nil then
		error(("Cannot use '%s' as a Maid key"):format(tostring(key)), 2)
	end

	local tasks = self._tasks
	local task = tasks[key]

	if task == value then
		return
	end

	tasks[key] = value

	if task then
		if type(task) == "function" then
			task()
		elseif typeof(task) == "RBXScriptConnection" then
			task:Disconnect()
		elseif task.Destroy then
			task:Destroy()
		end
	end
end

function Maid:GiveTask(task)
	if not task then
		error("Task cannot be false or nil", 2)
	end

	local taskId = #self._tasks + 1
	self[taskId] = task

	if type(task) == "table" and not task.Destroy then
		warn("[Maid.GiveTask] - Gave table task without .Destroy\n\n" .. debug.traceback())
	end

	return taskId
end

function Maid:GivePromise(promise)
	if not promise:IsPending() then
		return promise
	end

	local newPromise = promise.resolved(promise)
	local id = self:GiveTask(newPromise)

	newPromise:Finally(function()
		self[id] = nil
	end)

	return newPromise
end

function Maid:DoCleaning()
	local tasks = self._tasks

	for index, task in pairs(tasks) do
		if typeof(task) == "RBXScriptConnection" then
			tasks[index] = nil
			task:Disconnect()
		end
	end

	local index, task = next(tasks)
	while task ~= nil do
		tasks[index] = nil
		if type(task) == "function" then
			task()
		elseif typeof(task) == "RBXScriptConnection" then
			task:Disconnect()
		elseif task.Destroy then
			task:Destroy()
		end
		index, task = next(tasks)
	end
end

Maid.Destroy = Maid.DoCleaning

return Maid