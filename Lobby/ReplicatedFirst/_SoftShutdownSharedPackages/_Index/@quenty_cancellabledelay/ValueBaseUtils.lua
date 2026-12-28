local ValueBaseUtils = {}

function ValueBaseUtils.isValueBase(instance): boolean
	return typeof(instance) == "Instance" and instance.ClassName:sub(-5) == "Value"
end

function ValueBaseUtils.getOrCreateValue(parent, className, name, value): Instance?
	assert(typeof(parent) == "Instance", "Bad argument 'parent'")
	assert(type(className) == "string", "Bad argument 'instanceType'")
	assert(type(name) == "string", "Bad argument 'name'")

	local child = parent:FindFirstChild(name)
	if child then
		if not child:IsA(className) then
			warn(("[ValueBaseUtils.getOrCreateValue] - Value of type %q of name %q is of type %q in %s instead"):format(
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

function ValueBaseUtils.setValue(parent, className, name, value)
	assert(typeof(parent) == "Instance", "Bad argument 'parent'")
	assert(type(className) == "string", "Bad argument 'instanceType'")
	assert(type(name) == "string", "Bad argument 'name'")

	local child = parent:FindFirstChild(name)
	if child then
		if not child:IsA(className) then
			warn(("[ValueBaseUtils.setValue] - Value of type %q of name %q is of type %q in %s instead"):format(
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

function ValueBaseUtils.getValue(instance, className, childName, p)
	assert(typeof(instance) == "Instance", "Bad argument 'parent'")
	assert(type(className) == "string", "Bad argument 'instanceType'")
	assert(type(childName) == "string", "Bad argument 'name'")

	local child = instance:FindFirstChild(childName)
	if child then
		if child:IsA(className) then
			return child.Value
		end
		warn(("[ValueBaseUtils.getValue] - Value of type %q of name %q is of type %q in %s instead"):format(
			className,
			childName,
			child.ClassName,
			child:GetFullName()
		))
		return nil
	end

	return p
end

function ValueBaseUtils.createGetSet(className, name)
	assert(type(className) == "string", "Bad argument 'instanceType'")
	assert(type(name) == "string", "Bad argument 'name'")

	return function(instance, p)
		assert(typeof(instance) == "Instance", "Bad argument 'parent'")

		return ValueBaseUtils.getValue(instance, className, name, p)
	end, function(instance, value)
		assert(typeof(instance) == "Instance", "Bad argument 'parent'")

		return ValueBaseUtils.setValue(instance, className, name, value)
	end, function(parent, value)
		return ValueBaseUtils.getOrCreateValue(parent, className, name, value)
	end
end

return ValueBaseUtils