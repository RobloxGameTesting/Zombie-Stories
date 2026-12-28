local AutoShoot = {}

local RaycastUtil = require("../../../Utils/RaycastUtil")

AutoShoot.LastTarget = os.clock()

function AutoShoot:CheckTarget()
	local result = RaycastUtil.CastBaseRay()

	local instance = result.Instance

	if instance then
		if instance:IsDescendantOf(workspace.Zombies) then
			local model = instance:FindFirstAncestorWhichIsA("Model")
			if model and (model:GetAttribute("Health") or 100) > 0 then
				AutoShoot.LastTarget = os.clock() + 0.05
				return true
			end
		end

		return os.clock() < AutoShoot.LastTarget
	end
end

return AutoShoot