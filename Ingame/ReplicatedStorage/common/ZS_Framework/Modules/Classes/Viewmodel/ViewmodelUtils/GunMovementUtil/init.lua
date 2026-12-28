local GunMovementUtil = {}

local inertia = require(script:WaitForChild("inertia"))
local directional = require(script:WaitForChild("directional"))

function GunMovementUtil:Update(p, p2)
	directional.Update(p)
	local v, v2 = inertia.Update(p, p2)
	return v, v2
end

return GunMovementUtil