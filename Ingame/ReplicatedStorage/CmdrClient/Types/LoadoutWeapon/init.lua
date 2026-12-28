local Util = require("../Shared/Util")
local ItemData = require(game.ReplicatedStorage.common:WaitForChild("ItemData"))
local Resolver = require(script.Resolver)

local candidates = Resolver.Candidates(ItemData.List)

local v = {
	Transform = function(text)
		return Resolver.Resolve(candidates, text)
	end,
	Validate = Resolver.Validate,
	Autocomplete = Resolver.Autocomplete,
	Parse = Resolver.Parse,
}

return function(registry)
	registry:RegisterType("loadoutWeapon", v)
	registry:RegisterType("loadoutWeapons", Util.MakeListableType(v))
end