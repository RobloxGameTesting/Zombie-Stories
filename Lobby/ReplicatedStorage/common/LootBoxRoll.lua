local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemData = require(ReplicatedStorage.common:WaitForChild("ItemData"))
local LevelInfo = require(ReplicatedStorage.common:WaitForChild("LevelInfo"))

local LootBoxRoll = {}

function LootBoxRoll.ChooseRarity(items, object: Random)
	local integer = object:NextInteger(1, 100)
	local sum = 0
	for k, item in pairs(items) do
		sum += item
		if sum >= integer then
			return k
		end
	end
	return nil
end

function LootBoxRoll.BuildPool(p, p2, p3)
	local slot = p.Slot
	local pool = {}

	for k, v in pairs(ItemData:GetByCriteria("All", p2, slot, true)) do
		if not v.InBoxes then
			continue
		end

		if slot == "Outfit" then
			if not LevelInfo.OwnsWeapon(p3, k) then
				table.insert(pool, k)
			end
		elseif slot == "Arcade" then
			if v.ArcadeSkin then
				table.insert(pool, k)
			end
		elseif slot == "Cyberpunk" then
			if v.CyberpunkSkin then
				table.insert(pool, k)
			end
		elseif not v.ArcadeSkin and not v.WorldCupSkin and not v.CyberpunkSkin then
			table.insert(pool, k)
		end
	end

	return pool
end

return LootBoxRoll