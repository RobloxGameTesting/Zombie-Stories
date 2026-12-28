local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Util = require("../Shared/Util")
local AnnouncementScopes = require(ReplicatedStorage.common.ZS_Shared.Data.AnnouncementScopes)

local v = {
	DisplayName = "Announcement scope",
	Prefixes = "",

	Transform = function(text)
		local fuzzyFinder = Util.MakeFuzzyFinder(AnnouncementScopes.Names)
		return fuzzyFinder(text)
	end,

	Validate = function(list): (boolean, string)
		return #list > 0, "No announcement scope with that name exists."
	end,

	Autocomplete = function(p)
		return p
	end,

	Parse = function(list)
		return list[1]
	end,
}

return function(registry)
	registry:RegisterType("announceScope", v)
end