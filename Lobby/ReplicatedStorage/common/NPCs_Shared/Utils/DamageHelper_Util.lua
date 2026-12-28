local dict = {}
local uidSets = {}

local function deepCopy(items)
	local result = {}
	for k, item in pairs(items) do
		if type(item) == "table" then
			item = deepCopy(item)
		end
		result[k] = item
	end
	return result
end

local DamageHelperUtil = {}

function DamageHelperUtil.GetHPList(_, instance)
	if not uidSets[instance] then
		local uidSet = {}
		for _, part in instance:GetChildren() do
			if part:IsA("BasePart") and part.CanQuery then
				assert(part:GetAttribute("uid"), "uid doesn't exist!")
				uidSet[part:GetAttribute("uid")] = true
			end
		end
		uidSets[instance] = uidSet
	end
	return uidSets[instance]
end

function DamageHelperUtil.GetArmorHPList(_, instance)
	if not dict[instance] then
		local v = { HPDir = {} }
		if instance:FindFirstChild("Hitboxes") and instance.Hitboxes:FindFirstChild("Armor") then
			for _, child in instance.Hitboxes.Armor:GetChildren() do
				if not child:GetAttribute("ArmorHealth") then
					warn(child, "does not have a set armor health. Setting to 25")
					child:SetAttribute("ArmorHealth", 25)
				end
				if not child:GetAttribute("ArmorLevel") then
					warn(child, "does not have a set armor level. Setting to 1")
					child:SetAttribute("ArmorLevel", 1)
				end

				table.insert(v.HPDir, {
					HP = child:GetAttribute("ArmorHealth"),
					Lvl = child:GetAttribute("ArmorLevel"),
					Wall = child:GetAttribute("IsWall") == true,
				})
				local len = #v.HPDir
				for _, child2 in child:GetChildren() do
					assert(child2:GetAttribute("uid"), "uid doesn't exist!")
					v[child2:GetAttribute("uid")] = { len, child.Name }
				end
			end
		end
		dict[instance] = v
	end
	return deepCopy(dict[instance])
end

function DamageHelperUtil.IsWallHit(p, key: string?): boolean
	local armorHPs = p and p.ArmorHPs
	local armorHP = armorHPs and key and armorHPs[key]
	return armorHP ~= nil and armorHPs.HPDir[armorHP[1]].Wall == true
end

function DamageHelperUtil.GenUIDTable(_, instance)
	local descendantsByUid = {}
	for _, descendant in instance:GetDescendants() do
		if descendant:GetAttribute("uid") then
			descendantsByUid[descendant:GetAttribute("uid")] = descendant
		end
	end
	return descendantsByUid
end

return DamageHelperUtil