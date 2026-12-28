local SlashTrailUtil = {}

local childNames = { "KeyParts", "Weapon" }

function SlashTrailUtil.Collect(instance)
	local trails = {}
	for _, childName in childNames do
		local child = instance:FindFirstChild(childName)
		if not child then
			continue
		end
		for _, trail in child:QueryDescendants(".SlashTrail, #SlashTrail") do
			if trail:IsA("Trail") then
				trail.Enabled = false
				table.insert(trails, trail)
			end
		end
	end
	return trails
end

function SlashTrailUtil.CollectDeferred(self, model)
	task.defer(function()
		if self.Model ~= model then
			return
		end
		self.SlashTrails = SlashTrailUtil.Collect(model)
	end)
end

function SlashTrailUtil.SetEnabled(items, enabled: boolean)
	if not items then
		return
	end
	for _, item in items do
		item.Enabled = enabled
	end
end

return SlashTrailUtil