local Util = require("../Shared/Util")

return function(registry)
	local functions = {
		Transform = function(text)
			local fuzzyFinder = Util.MakeFuzzyFinder(registry:GetCommandNames())

			return fuzzyFinder(text)
		end,

		Validate = function(list): (boolean, string)
			return #list > 0, "No command with that name could be found."
		end,

		Autocomplete = function(p)
			return p
		end,

		Parse = function(list)
			return list[1]
		end,
	}

	registry:RegisterType("command", functions)
	registry:RegisterType("commands", Util.MakeListableType(functions))
end