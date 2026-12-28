local loaded = require(script.Parent.loader).load(script)

local Signal = loaded("Signal")
local Maid = loaded("Maid")
local Observable = loaded("Observable")

local ValueObject = {}
ValueObject.ClassName = "ValueObject"

function ValueObject.new(value)
	local self = {}

	rawset(self, "_value", value)

	self._maid = Maid.new()

	self.Changed = Signal.new()
	self._maid:GiveTask(self.Changed)

	return setmetatable(self, ValueObject)
end

function ValueObject.fromObservable(object)
	local valueObject = ValueObject.new()

	valueObject._maid:GiveTask(object:Subscribe(function(value)
		valueObject.Value = value
	end))

	return valueObject
end

function ValueObject.isValueObject(value): boolean
	return type(value) == "table" and getmetatable(value) == ValueObject
end

function ValueObject:Observe()
	return Observable.new(function(resolve)
		if not self.Destroy then
			warn("[ValueObject.observeValue] - Connecting to dead ValueObject")

			resolve:Complete()
			return
		end

		local maid = Maid.new()

		maid:GiveTask(self.Changed:Connect(function()
			resolve:Fire(self.Value)
		end))

		resolve:Fire(self.Value)

		return maid
	end)
end

function ValueObject:__index(key)
	if key == "Value" then
		return self._value
	elseif ValueObject[key] then
		return ValueObject[key]
	elseif key == "_value" then
		return nil
	end
	error(("%q is not a member of ValueObject"):format(tostring(key)))
end

function ValueObject:__newindex(key, value)
	if key == "Value" then
		local result = rawget(self, "_value")
		if result ~= value then
			rawset(self, "_value", value)

			local maid = Maid.new()

			self.Changed:Fire(value, result, maid)

			self._maid._valueMaid = maid
		end
	else
		error(("%q is not a member of ValueObject"):format(tostring(key)))
	end
end

function ValueObject:Destroy()
	rawset(self, "_value", nil)
	self._maid:DoCleaning()
	setmetatable(self, nil)
end

return ValueObject