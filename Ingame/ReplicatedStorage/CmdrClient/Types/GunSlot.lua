local Util = require("../Shared/Util")
local list = {
	"Primary",
	"Secondary",
}

local v = {
	DisplayName = "Gun slot",
	Prefixes = "",

	Transform = function(text)
		local fuzzyFinder = Util.MakeFuzzyFinder(list)
		return fuzzyFinder(text)
	end,

	Validate = function(list): (boolean, string)
		return #list > 0, "No slot with that name exists."
	end,

	Autocomplete = function(p)
		return p
	end,

	Parse = function(list)
		return list[1]
	end,
}

return function(registry)
	registry:RegisterType("gunSlot", v)
end