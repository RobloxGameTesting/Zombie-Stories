local parent = script.Parent.Parent
local PubTypes = require(parent.PubTypes)

local Cleanup = {}
Cleanup.type = "SpecialKey"
Cleanup.kind = "Cleanup"
Cleanup.stage = "observer"

function Cleanup:apply(p, _, list)
	table.insert(list, p)
end

return Cleanup