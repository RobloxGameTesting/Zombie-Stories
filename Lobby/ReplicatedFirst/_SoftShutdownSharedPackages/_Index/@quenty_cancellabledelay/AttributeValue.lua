local loaded = require(script.Parent.loader).load(script)

local RxAttributeUtils = loaded("RxAttributeUtils")

local AttributeValue = {}
AttributeValue.ClassName = "AttributeValue"
AttributeValue.__index = AttributeValue

function AttributeValue.new(object, attributeName, defaultValue)
	assert(typeof(object) == "Instance", "Bad object")
	assert(type(attributeName) == "string", "Bad attributeName")

	local self = {
		_object = object,
		_attributeName = attributeName,
		_defaultValue = defaultValue,
	}

	if defaultValue ~= nil and self._object:GetAttribute(self._attributeName) == nil then
		self._object:SetAttribute(rawget(self, "_attributeName"), defaultValue)
	end

	return setmetatable(self, AttributeValue)
end

function AttributeValue:Observe()
	return RxAttributeUtils.observeAttribute(self._object, self._attributeName, rawget(self, "_defaultValue"))
end

function AttributeValue:__index(key)
	if key == "Value" then
		local attribute = self._object:GetAttribute(rawget(self, "_attributeName"))
		local result = rawget(self, "_defaultValue")
		if attribute == nil then
			return result
		end
		return attribute
	end
	if key == "Changed" then
		return self._object:GetAttributeChangedSignal(self._attributeName)
	elseif AttributeValue[key] then
		return AttributeValue[key]
	end
	error(("%q is not a member of AttributeValue"):format(tostring(key)))
end

function AttributeValue:__newindex(key, value)
	if key == "Value" then
		self._object:SetAttribute(rawget(self, "_attributeName"), value)
	else
		error(("%q is not a member of AttributeValue"):format(tostring(key)))
	end
end

return AttributeValue