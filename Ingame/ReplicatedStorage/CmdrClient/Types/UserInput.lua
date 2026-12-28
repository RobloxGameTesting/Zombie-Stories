-- 2 of 3 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: the main chunk

local Util = require("../Shared/Util")

local combinedInputEnums = Enum.UserInputType:GetEnumItems()

for _, enumItem in pairs(Enum.KeyCode:GetEnumItems()) do
	combinedInputEnums[#combinedInputEnums + 1] = enumItem
end

local userInputType = {
	Transform = function(text)
		local findEnum = Util.MakeFuzzyFinder(combinedInputEnums)

		return findEnum(text)
	end,

	Validate = function(list): boolean
		return #list > 0
	end,

	Autocomplete = function(p)
		return Util.GetNames(p)
	end,

	Parse = function(list)
		return list[1]
	end,
}

return function(cmdr)
	cmdr:RegisterType("userInput", userInputType)
	cmdr:RegisterType("userInputs", Util.MakeListableType(userInputType))
end