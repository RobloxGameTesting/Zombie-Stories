local function any(p)
	return p
end

local function boolean(value)
	assert(type(value) == "boolean")

	return value
end

local function thread(p)
	assert(type(p) == "thread")

	return p
end

local function fn(p)
	assert(p == nil)

	return p
end

local function number(value)
	assert(type(value) == "number")
	assert(value == value)

	return value
end

local function str(value)
	assert(type(value) == "string")

	return value
end

local function Or(callback, callback2)
	return function(p)
		local success = pcall(callback, p)

		if success then
			return p
		end

		local success2 = pcall(callback2, p)

		if success2 then
			return p
		end

		error("Union check failed")
	end
end

local function And(callback, callback2)
	return function(p)
		local success = pcall(callback, p)

		if not success then
			error("Intersection check failed")
		end

		local success2 = pcall(callback2, p)

		if not success2 then
			error("Intersection check failed")
		end

		return p
	end
end

local function Optional(callback)
	return function(p)
		if p == nil then
			return nil
		end
		return callback(p)
	end
end

local function Literal(p) -- 1 equivalent call inferred from this helper
	return function(p2)
		assert(p2 == p)

		return p2
	end
end

local function Map(callback, literal) -- 1 equivalent call inferred from this helper
	return function(items)
		assert(type(items) == "table")

		for k, item in items do
			callback(k)
			literal(item)
		end

		return items
	end
end

local function Set(callback)
	return Map(callback, Literal(true)) -- inferred equivalent call
end

local function List(callback)
	return function(list)
		assert(type(list) == "table")

		for i = 1, table.maxn(list) do
			callback(list[i])
		end

		return list
	end
end

local function integer(value)
	assert(type(value) == "number")
	assert(value % 1 == 0)

	return value
end

local function NumberMin(min: number)
	return function(value)
		assert(type(value) == "number")
		assert(value >= min)

		return value
	end
end

local function NumberMax(max: number)
	return function(value)
		assert(type(value) == "number")
		assert(value <= max)

		return value
	end
end

local function NumberMinMax(min: number, p: number)
	return function(value)
		assert(type(value) == "number")
		assert(value > min)
		assert(value < p)

		return value
	end
end

local function cframe(p)
	assert(typeof(p) == "CFrame")
	assert(p == p)

	return p
end

local function color(p)
	assert(typeof(p) == "Color3")
	assert(p == p)

	return p
end

local function dateTime(p)
	assert(typeof(p) == "DateTime")

	return p
end

local function instance(instance2)
	assert(typeof(instance2) == "Instance")

	return instance2
end

local function vector(p)
	assert(typeof(p) == "Vector2")
	assert(p == p)

	return p
end

local function vector2int16(p)
	assert(typeof(p) == "Vector2int16")

	return p
end

local function vector_2(p)
	assert(typeof(p) == "Vector3")
	assert(p == p)

	return p
end

local function vector3int16(p)
	assert(typeof(p) == "Vector3int16")

	return p
end

local function Check(callback)
	return function(p)
		return pcall(callback, p)
	end
end

return {
	Any = any,
	Boolean = boolean,
	Thread = thread,
	Nil = fn,
	Number = number,
	String = str,
	Optional = Optional,
	Literal = Literal,
	Or = Or,
	And = And,
	Map = Map,
	Set = Set,
	List = List,
	Integer = integer,
	NumberMin = NumberMin,
	NumberMax = NumberMax,
	NumberMinMax = NumberMinMax,
	CFrame = cframe,
	Color3 = color,
	DateTime = dateTime,
	Instance = instance,
	Vector2 = vector,
	Vector2int16 = vector2int16,
	Vector3 = vector_2,
	Vector3int16 = vector3int16,
	Check = Check,
}