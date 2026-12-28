local LinearValue = {}
LinearValue.ClassName = "LinearValue"
LinearValue.__index = LinearValue

function LinearValue.new(constructor, values)
	return setmetatable({
		_constructor = constructor,
		_values = values,
	}, LinearValue)
end

function LinearValue.isLinear(value): boolean
	return type(value) == "table" and getmetatable(value) == LinearValue
end

function LinearValue:ToBaseValue()
	return self._constructor(unpack(self._values))
end

local function operation(callback) -- 4 equivalent calls inferred from this helper
	return function(value, value2)
		if LinearValue.isLinear(value) and LinearValue.isLinear(value2) then
			assert(value._constructor == value2._constructor, "a is not the same type of linearValue as b")

			local values = {}
			for i = 1, #value._values do
				values[i] = callback(value._values[i], value2._values[i])
			end
			return LinearValue.new(value._constructor, values)
		elseif LinearValue.isLinear(value) then
			if type(value2) == "number" then
				local values = {}
				for i = 1, #value._values do
					values[i] = callback(value._values[i], value2)
				end
				return LinearValue.new(value._constructor, values)
			end
			error("Bad type (b)")
		elseif LinearValue.isLinear(value2) then
			if type(value) == "number" then
				local values = {}
				for i = 1, #value2._values do
					values[i] = callback(value, value2._values[i])
				end
				return LinearValue.new(value2._constructor, values)
			end
			error("Bad type (a)")
		else
			error("Neither value is a linearValue")
		end
	end
end

function LinearValue:GetMagnitude(): number
	local sum = 0
	for i = 1, #self._values do
		local value = self._values[i]
		sum += value * value
	end
	return math.sqrt(sum)
end

function LinearValue:__index(key)
	if LinearValue[key] then
		return LinearValue[key]
	elseif key == "magnitude" then
		return self:GetMagnitude()
	end
	return nil
end

LinearValue.__add = operation(function(a, b) -- inferred equivalent call
	return a + b
end)

LinearValue.__sub = operation(function(a, b) -- inferred equivalent call
	return a - b
end)

LinearValue.__mul = operation(function(a, b) -- inferred equivalent call
	return a * b
end)

LinearValue.__div = operation(function(a, b) -- inferred equivalent call
	return a / b
end)

function LinearValue.__eq(_, b, p): boolean
	if LinearValue.isLinear(b) and LinearValue.isLinear(p) then
		if #b._values ~= #p._values then
			return false
		end

		for i = 1, #b._values do
			if b._values[i] ~= p._values[i] then
				return false
			end
		end

		return true
	end
	return false
end

return LinearValue