local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local xtypeof = require(Package.Utility.xtypeof)

local function unwrap(object, flag: boolean?)
	return if xtypeof(object) == "State" then object:get(flag) else object
end

return unwrap