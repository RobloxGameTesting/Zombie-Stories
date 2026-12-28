local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local logError = require(Package.Logging.logError)
local xtypeof = require(Package.Utility.xtypeof)

local Ref = {}
Ref.type = "SpecialKey"
Ref.kind = "Ref"
Ref.stage = "observer"

function Ref:apply(object, p, list)
	if xtypeof(object) ~= "State" or object.kind ~= "Value" then
		logError("invalidRefType")
	else
		object:set(p)
		table.insert(list, function()
			object:set(nil)
		end)
	end
end

return Ref