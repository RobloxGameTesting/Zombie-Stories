local loaded = require(script.Parent.loader).load(script)

local Promise = loaded("Promise")

return function(instance, propertyName)
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(type(propertyName) == "string", "Bad propertyName")

	local entry = instance[propertyName]
	if entry then
		return Promise.resolved(entry)
	end

	local promise = Promise.new()

	local connection
	promise:Finally(function()
		if connection then
			connection:Disconnect()
		end
	end)

	connection = instance:GetPropertyChangedSignal(propertyName):Connect(function()
		if instance[propertyName] then
			promise:Resolve(instance[propertyName])
		end
	end)

	return promise
end