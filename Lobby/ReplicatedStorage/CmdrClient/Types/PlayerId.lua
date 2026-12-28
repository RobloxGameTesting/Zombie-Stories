-- 3 of 4 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: the main chunk

local Util = require("../Shared/Util")
local Players = game:GetService("Players")

local nameCache = {}
local function getUserId(name) -- 2 equivalent calls inferred from this helper
	if nameCache[name] then
		return nameCache[name]
	elseif Players:FindFirstChild(name) then
		nameCache[name] = Players[name].UserId
		return Players[name].UserId
	end
	local ok, userid = pcall(Players.GetUserIdFromNameAsync, Players, name)

	if not ok then
		return nil
	end

	nameCache[name] = userid
	return userid
end

local playerIdType = {
	DisplayName = "Full Player Name",
	Prefixes = "# integer",

	Transform = function(text)
		local findPlayer = Util.MakeFuzzyFinder(Players:GetPlayers())

		return text, findPlayer(text)
	end,

	ValidateOnce = function(name): (boolean, string)
		return getUserId(name) ~= nil, "No player with that name could be found." -- inferred equivalent call
	end,

	Autocomplete = function(_, p)
		return Util.GetNames(p)
	end,

	Parse = function(name)
		return getUserId(name) -- inferred equivalent call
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
	cmdr:RegisterType("playerId", playerIdType)
	cmdr:RegisterType("playerIds", Util.MakeListableType(playerIdType, { Prefixes = "# integers" }))
end