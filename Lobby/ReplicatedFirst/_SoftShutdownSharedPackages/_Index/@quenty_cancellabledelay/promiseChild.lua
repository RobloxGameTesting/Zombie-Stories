local loaded = require(script.Parent.loader).load(script)

local Promise = loaded("Promise")

return function(instance, childName, timeout)
	local child = instance:FindFirstChild(childName)
	if child then
		return Promise.resolved(child)
	end

	return Promise.spawn(function(callback, callback2)
		local child = instance:WaitForChild(childName, timeout)

		if child then
			callback(child)
		else
			callback2("Timed out")
		end
	end)
end