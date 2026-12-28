local ReplicatedStorage = game:GetService("ReplicatedStorage")
local zap = require(ReplicatedStorage.common.zap)

local HitReg = {}

local list = {}

local hits = {}

function HitReg:Register(p)
	table.insert(list, p)
end

function HitReg:ProcessHit(raycastResult: RaycastResult, p, flag: boolean?)
	local instance = raycastResult.Instance
	if not instance then
		return nil
	end

	for _, item in list do
		if item.validate(instance) then
			local result = item.onHitClient(raycastResult, p)

			if not flag then
				local networkData = item.buildNetworkData(raycastResult, p)
				if networkData then
					if not hits[item.moduleId] then
						hits[item.moduleId] = {}
					end
					table.insert(hits[item.moduleId], networkData)
				end
			end

			return result
		end
	end

	return nil
end

function HitReg:ProcessNetworkQueue()
	for moduleId, hits2 in hits do
		if #hits2 > 0 then
			zap.HitRegClaim.Fire({
				moduleId = moduleId,
				hits = hits2,
			})
		end
	end
	table.clear(hits)
end

return HitReg