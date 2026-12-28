local Spawn = require(script.Parent.Spawn)

local class = {}
class.__index = class

local function Disconnect(p, root)
	if p.Root == root then
		p.Root = root.Next
	else
		local root2 = p.Root

		while root2 do
			if root2.Next == root then
				root2.Next = root.Next
				return
			end

			root2 = root2.Next
		end
	end
end

function class:Connect(callback)
	local root = {
		Next = self.Root,
		Callback = callback,
	}

	self.Root = root

	return function()
		Disconnect(self, root)
	end
end

function class:Wait()
	local thread = coroutine.running()
	local connection

	connection = self:Connect(function(...)
		connection()
		coroutine.resume(thread, ...)
	end)

	return coroutine.yield()
end

function class:Once(callback)
	local connection

	connection = self:Connect(function(...)
		connection()
		callback(...)
	end)

	return connection
end

function class:Fire(...)
	local root = self.Root

	while root do
		Spawn(root.Callback, ...)
		root = root.Next
	end
end

function class:DisconnectAll()
	self.Root = nil
end

return function()
	return setmetatable({ Root = nil }, class)
end