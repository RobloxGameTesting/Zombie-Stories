local Util = require("../Shared/Util")
local common = game.ReplicatedStorage.common
local NPCRegistry = require(common.NPCRegistry)

local list = {}

for k in NPCRegistry:GetAllNPCs() do
	table.insert(list, k)
end
NPCRegistry.NPCAdded:Connect(function(p)
	table.insert(list, p.UID)
end)
NPCRegistry.NPCRemoved:Connect(function(p)
	table.remove(list, table.find(list, p.UID))
end)

local functions = {
	Transform = function(text)
		local fuzzyFinder = Util.MakeFuzzyFinder(list)
		return fuzzyFinder(text)
	end,

	Validate = function(list): (boolean, string)
		return #list > 0, "No NPC with that UID could be found."
	end,

	Autocomplete = function(p)
		return Util.GetNames(p)
	end,

	Parse = function(list)
		return NPCRegistry:GetNPC(list[1])
	end,
}

return function(registry)
	registry:RegisterType("npc", functions)
	registry:RegisterType("npcs", Util.MakeListableType(functions))
end