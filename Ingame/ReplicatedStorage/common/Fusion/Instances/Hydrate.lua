local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local applyInstanceProps = require(Package.Instances.applyInstanceProps)

local function Hydrate(p)
	return function(p2)
		applyInstanceProps(p2, p)
		return p
	end
end

return Hydrate