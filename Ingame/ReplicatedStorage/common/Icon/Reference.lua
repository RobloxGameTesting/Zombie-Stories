-- 3 of 3 functions are the same as in topbarplus 3.2.0 (1ForeverHD/TopbarPlus, MPL-2.0) and take their names from there

local replicatedStorage = game:GetService("ReplicatedStorage")
local Reference = {}
Reference.objectName = "TopbarPlusReference"

function Reference.addToReplicatedStorage()
	local existingItem = replicatedStorage:FindFirstChild(Reference.objectName)
	if existingItem then
		return false
	end
	local objectValue = Instance.new("ObjectValue")
	objectValue.Name = Reference.objectName
	objectValue.Value = script.Parent
	objectValue.Parent = replicatedStorage
	return objectValue
end

function Reference.getObject()
	local objectValue = replicatedStorage:FindFirstChild(Reference.objectName)
	if objectValue then
		return objectValue
	end
	return false
end

return Reference