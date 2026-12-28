local Util = require("../Shared/Util")
local ItemData = require(game.ReplicatedStorage.common:WaitForChild("ItemData"))
local list = {}
for _, item in pairs(ItemData.List) do
	table.insert(list, item)
end

local v = {
	DisplayName = "Item name",
	Prefixes = "# integer",

	Transform = function(text)
		local fuzzyFinder = Util.MakeFuzzyFinder(list)
		return fuzzyFinder(text)
	end,

	Validate = function(list): (boolean, string)
		return #list > 0, "No item with that name could be found."
	end,

	Autocomplete = function(p)
		return Util.GetNames(p)
	end,

	Parse = function(list)
		return list[1].Id
	end,
}

return function(registry)
	registry:RegisterType("itemId", v)
	registry:RegisterType("itemIds", Util.MakeListableType(v, { Prefixes = "# integers" }))
end