local loaded = require(script.Parent.loader).load(script)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ResourceConstants = loaded("ResourceConstants")

if not RunService:IsRunning() then
	return function(p)
		local remoteFunction = Instance.new("RemoteFunction")
		remoteFunction.Name = "Mock" .. p
		remoteFunction.Archivable = false

		return remoteFunction
	end
end
if RunService:IsServer() then
	return function(name): Instance?
		assert(type(name) == "string", "Bad name")

		local folder = ReplicatedStorage:FindFirstChild(ResourceConstants.REMOTE_FUNCTION_STORAGE_NAME)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = ResourceConstants.REMOTE_FUNCTION_STORAGE_NAME
			folder.Archivable = false
			folder.Parent = ReplicatedStorage
		end

		local child = folder:FindFirstChild(name)
		if child then
			return child
		end

		local remoteFunction = Instance.new("RemoteFunction")
		remoteFunction.Name = name
		remoteFunction.Archivable = false
		remoteFunction.Parent = folder

		return remoteFunction
	end
end
return function(name)
	assert(type(name) == "string", "Bad name")

	return ReplicatedStorage:WaitForChild(ResourceConstants.REMOTE_FUNCTION_STORAGE_NAME):WaitForChild(name)
end