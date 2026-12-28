-- 3 of 3 functions are the same as in ZonePlus 3.2.0 (1ForeverHD/ZonePlus, MIT) and take their names from there

local replicatedStorage = game:GetService("ReplicatedStorage")
local ZonePlusReference = {}

function ZonePlusReference.addToReplicatedStorage()
	local existingItem = replicatedStorage:FindFirstChild(script.Name)
	if existingItem then
		return false
	end
	local objectValue = Instance.new("ObjectValue")
	objectValue.Name = script.Name
	objectValue.Value = script.Parent
	objectValue.Parent = replicatedStorage
	local locationValue = Instance.new("BoolValue")
	locationValue.Name = game:GetService("RunService"):IsClient() and "Client" or "Server"
	locationValue.Value = true
	locationValue.Parent = objectValue
	return objectValue
end

function ZonePlusReference.getObject()
	local objectValue = replicatedStorage:FindFirstChild(script.Name)
	if objectValue then
		return objectValue
	end
	return false
end

return ZonePlusReference