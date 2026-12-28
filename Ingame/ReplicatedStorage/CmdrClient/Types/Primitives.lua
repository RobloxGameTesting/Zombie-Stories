-- 8 of 9 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: the main chunk

local Util = require("../Shared/Util")

local stringType = {
	Validate = function(value): boolean
		return value ~= nil
	end,

	Parse = function(p): string
		return tostring(p)
	end,
}

local numberType = {
	Transform = function(text): number?
		return tonumber(text)
	end,

	Validate = function(value): boolean
		return value ~= nil
	end,

	Parse = function(p)
		return p
	end,
}

local intType = {
	Transform = function(text): number?
		return tonumber(text)
	end,

	Validate = function(value: number?): (boolean, string)
		return value ~= nil and value == math.floor(value), "Only whole numbers are valid."
	end,

	Parse = function(p)
		return p
	end,
}

local positiveIntType = {
	Transform = function(text): number?
		return tonumber(text)
	end,

	Validate = function(value: number?): (boolean, string)
		return value ~= nil and value == math.floor(value) and value > 0, "Only positive whole numbers are valid."
	end,

	Parse = function(p)
		return p
	end,
}

local nonNegativeIntType = {
	Transform = function(text): number?
		return tonumber(text)
	end,

	Validate = function(value: number?): (boolean, string)
		return value ~= nil and value == math.floor(value) and value >= 0, "Only non-negative whole numbers are valid."
	end,

	Parse = function(p)
		return p
	end,
}

local byteType = {
	Transform = function(text): number?
		return tonumber(text)
	end,

	Validate = function(value: number?): (boolean, string)
		return value ~= nil and value == math.floor(value) and value >= 0 and value <= 255, "Only bytes are valid."
	end,

	Parse = function(p)
		return p
	end,
}

local digitType = {
	Transform = function(text): number?
		return tonumber(text)
	end,

	Validate = function(value: number?): (boolean, string)
		return value ~= nil and value == math.floor(value) and value >= 0 and value <= 9, "Only digits are valid."
	end,

	Parse = function(p)
		return p
	end,
}

local truthy = Util.MakeDictionary({ "true", "t", "yes", "y", "on", "enable", "enabled", "1", "+" })
local falsy = Util.MakeDictionary({ "false", "f", "no", "n", "off", "disable", "disabled", "0", "-" })

local boolType = {
	Transform = function(text): string
		return text:lower()
	end,

	Validate = function(value): (boolean, string)
		return truthy[value] ~= nil or falsy[value] ~= nil, "Please use true/yes/on or false/no/off."
	end,

	Parse = function(value): boolean?
		if truthy[value] then
			return true
		elseif falsy[value] then
			return false
		end
		return nil
	end,
}

return function(cmdr)
	cmdr:RegisterType("string", stringType)
	cmdr:RegisterType("number", numberType)
	cmdr:RegisterType("integer", intType)
	cmdr:RegisterType("positiveInteger", positiveIntType)
	cmdr:RegisterType("nonNegativeInteger", nonNegativeIntType)
	cmdr:RegisterType("byte", byteType)
	cmdr:RegisterType("digit", digitType)
	cmdr:RegisterType("boolean", boolType)

	cmdr:RegisterType("strings", Util.MakeListableType(stringType))
	cmdr:RegisterType("numbers", Util.MakeListableType(numberType))
	cmdr:RegisterType("integers", Util.MakeListableType(intType))
	cmdr:RegisterType("positiveIntegers", Util.MakeListableType(positiveIntType))
	cmdr:RegisterType("nonNegativeIntegers", Util.MakeListableType(nonNegativeIntType))
	cmdr:RegisterType("bytes", Util.MakeListableType(byteType))
	cmdr:RegisterType("digits", Util.MakeListableType(digitType))
	cmdr:RegisterType("booleans", Util.MakeListableType(boolType))
end