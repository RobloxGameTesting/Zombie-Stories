local loaded = require(script.Parent.loader).load(script)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GetRemoteFunction = loaded("GetRemoteFunction")
local Promise = loaded("Promise")
local ResourceConstants = loaded("ResourceConstants")

if not RunService:IsRunning() then
	return function(p)
		return Promise.resolved(GetRemoteFunction(p))
	end
end
if RunService:IsServer() then
	return function(p)
		return Promise.resolved(GetRemoteFunction(p))
	end
end
return function(name)
	assert(type(name) == "string", "Bad name")

	local child = ReplicatedStorage:FindFirstChild(ResourceConstants.REMOTE_FUNCTION_STORAGE_NAME)
	if child then
		local child2 = child:FindFirstChild(name)
		if child2 then
			return Promise.resolved(child2)
		end
	end

	return Promise.spawn(function(callback, _)
		callback(GetRemoteFunction(name))
	end)
end