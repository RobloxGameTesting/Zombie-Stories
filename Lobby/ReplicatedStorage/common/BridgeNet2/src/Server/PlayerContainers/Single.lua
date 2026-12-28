local Types = require("../../Types")
local Output = require("../../Utilities/Output")

return function(value, ...)
	Output.warnAssert(select("#", ...) == 0, "incorrect number of arguments passed to player container")

	return { kind = "single", value = value }
end