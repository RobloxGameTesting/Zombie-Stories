local Util = require("../Shared/Util")
local list = {
	"GAME",
	"MULTI",
	"TRADE",
	"MUTE",
}

local v = {
	DisplayName = "Item name",
	Prefixes = "",

	Transform = function(text)
		local fuzzyFinder = Util.MakeFuzzyFinder(list)
		return fuzzyFinder(text)
	end,

	Validate = function(list): (boolean, string)
		return #list > 0, "No type with that name exists."
	end,

	Autocomplete = function(p)
		return p
	end,

	Parse = function(list)
		return list[1]
	end,
}

return function(registry)
	registry:RegisterType("banType", v)
end