-- 2 of 3 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: the main chunk

local Util = require("../Shared/Util")

local storedKeyType = {
	Validate = function(text)
		if text:match("^https?://.+$") then
			return true
		end

		return false, "URLs must begin with http:// or https://"
	end,

	Parse = function(p)
		return p
	end,
}

return function(cmdr)
	cmdr:RegisterType("url", storedKeyType)
	cmdr:RegisterType("urls", Util.MakeListableType(storedKeyType))
end