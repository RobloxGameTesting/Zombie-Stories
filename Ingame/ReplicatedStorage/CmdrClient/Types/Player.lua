-- 2 of 3 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: the main chunk

local Util = require("../Shared/Util")
local Players = game:GetService("Players")

local playerType = {
	Transform = function(text)
		local findPlayer = Util.MakeFuzzyFinder(Players:GetPlayers())

		return findPlayer(text)
	end,

	Validate = function(list): (boolean, string)
		return #list > 0, "No player with that name could be found."
	end,

	Autocomplete = function(p)
		return Util.GetNames(p)
	end,

	Parse = function(list)
		return list[1]
	end,

	Default = function(p)
		return p.Name
	end,

	ArgumentOperatorAliases = {
		me = ".",
		all = "*",
		others = "**",
		random = "?",
	},
}

return function(cmdr)
	cmdr:RegisterType("player", playerType)
	cmdr:RegisterType("players", Util.MakeListableType(playerType, { Prefixes = "% teamPlayers" }))
end