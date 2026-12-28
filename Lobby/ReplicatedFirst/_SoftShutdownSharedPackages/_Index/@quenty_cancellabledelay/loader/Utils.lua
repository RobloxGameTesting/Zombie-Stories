local Utils = {}

local function errorOnIndex(_, key)
	error(("Bad index %q"):format(tostring(key)), 2)
end

local v = {
	__index = errorOnIndex,
	__newindex = errorOnIndex,
}

function Utils.readonly(p)
	return setmetatable(p, v)
end

function Utils.copyTable(items)
	local result = {}
	for k, item in pairs(items) do
		result[k] = item
	end
	return result
end

function Utils.count(items)
	local count = 0
	for _, _ in pairs(items) do
		count += 1
	end
	return count
end

function Utils.getOrCreateValue(parent, className, name, value): Instance?
	assert(typeof(parent) == "Instance", "Bad argument 'parent'")
	assert(type(className) == "string", "Bad argument 'instanceType'")
	assert(type(name) == "string", "Bad argument 'name'")

	local child = parent:FindFirstChild(name)
	if child then
		if not child:IsA(className) then
			warn(("[Utils.getOrCreateValue] - Value of type %q of name %q is of type %q in %s instead"):format(
				className,
				name,
				child.ClassName,
				child:GetFullName()
			))
		end

		return child
	end
	local instance = Instance.new(className)
	instance.Name = name
	instance.Value = value
	instance.Parent = parent

	return instance
end

function Utils.getValue(instance, className, childName, p)
	assert(typeof(instance) == "Instance", "Bad argument 'parent'")
	assert(type(className) == "string", "Bad argument 'instanceType'")
	assert(type(childName) == "string", "Bad argument 'name'")

	local child = instance:FindFirstChild(childName)
	if child then
		if child:IsA(className) then
			return child.Value
		end
		warn(("[Utils.getValue] - Value of type %q of name %q is of type %q in %s instead"):format(
			className,
			childName,
			child.ClassName,
			child:GetFullName()
		))
		return nil
	end

	return p
end

function Utils.setValue(parent, className, name, value)
	assert(typeof(parent) == "Instance", "Bad argument 'parent'")
	assert(type(className) == "string", "Bad argument 'instanceType'")
	assert(type(name) == "string", "Bad argument 'name'")

	local child = parent:FindFirstChild(name)
	if child then
		if not child:IsA(className) then
			warn(("[Utils.setValue] - Value of type %q of name %q is of type %q in %s instead"):format(
				className,
				name,
				child.ClassName,
				child:GetFullName()
			))
		end

		child.Value = value
	else
		local instance = Instance.new(className)
		instance.Name = name
		instance.Value = value
		instance.Parent = parent
	end
end

function Utils.getOrCreateFolder(parent, name): Instance?
	local child = parent:FindFirstChild(name)
	if child then
		return child
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

return Utils