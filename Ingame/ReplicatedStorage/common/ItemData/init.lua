local ItemTable = require(script:WaitForChild("ItemTable"))

local function parseClassAccess(classAccess) -- 1 equivalent call inferred from this helper
	return {
		Assault = string.sub(classAccess, 1, 1) == "1",
		Medic = string.sub(classAccess, 2, 2) == "1",
		Support = string.sub(classAccess, 3, 3) == "1",
		Sniper = string.sub(classAccess, 4, 4) == "1",
	}
end

local statusEffectLibrary = script.Parent:FindFirstChild("statusEffectLibrary")
local module = statusEffectLibrary and require(statusEffectLibrary) or {}

local function plainDescription(description)
	if
		type(description) ~= "string"
		or not string.find(description, "<Status", 1, true) and not string.find(description, "<Text", 1, true)
	then
		return description
	end
	local text = string.gsub(description, "<Status%s[^>]-effect%s*=%s*(['\"])(.-)%1[^>]*/>", function(_, key)
		local entry = module[key]
		return entry and entry.Name or key
	end)
	return (string.gsub(text, "<Text[^>]*>(.-)</Text%s*>", "%1"))
end

local function parseItemData(ItemTable)
	local itemData = {}
	for id, item in pairs(ItemTable) do
		local description = plainDescription(item.Description)
		itemData[id] = {
			Name = item.Name,
			Id = id,
			Rarity = item.Rarity,
			Slot = item.Slot,
			Description = description,
			DescriptionSource = if description ~= item.Description then item.Description else nil,
			Featureable = item.Featureable == true,
			InBoxes = item.InBoxes == true,
			ArcadeSkin = item.ArcadeSkin == true,
			WorldCupSkin = item.WorldCupSkin == true,
			CyberpunkSkin = item.CyberpunkSkin == true,
			Price = item.Price,
			ClassAccess = parseClassAccess(item.ClassAccess), -- inferred equivalent call
			BaseWeaponId = item.BaseWeaponId,
			HasHats = item.HasHats,
			Inactive = item.Inactive,
		}
	end
	return itemData
end

local list = parseItemData(ItemTable)

local ItemData = {}
local dict = {}

function ItemData:ClassCanUse(key, key2)
	if list[key2] then
		return list[key2].ClassAccess[key]
	end
end

function ItemData:GetByCriteria(value: string?, rarity, slot, p)
	value = value or "All"
	rarity = rarity or "All"
	slot = slot or "All"
	p = p == true

	local text = table.concat({ value, rarity, slot, tostring(p) }, "|")

	if dict[text] then
		return dict[text]
	end
	local result = {}

	for k, item in pairs(list) do
		if
			value ~= "All" and not item.ClassAccess[value]
			or rarity ~= "All" and item.Rarity ~= rarity
			or p and not item.InBoxes
		then
			continue
		end

		if p then
			if item.ArcadeSkin then
				if slot ~= "Arcade" then
					continue
				end
				result[k] = item
				continue
			elseif item.WorldCupSkin then
				if slot ~= "WorldCup" then
					continue
				end
				result[k] = item
				continue
			elseif item.CyberpunkSkin then
				if slot ~= "Cyberpunk" then
					continue
				end
				result[k] = item
				continue
			end
		end

		if slot == "All" or item.Slot == slot then
			result[k] = item
		end
	end

	dict[text] = result
	return result
end

function ItemData:GetItemIdFromName(name)
	local itemId

	for k, item in pairs(ItemData.List) do
		if item.Name == name then
			itemId = k
			break
		end
	end

	return itemId
end

function ItemData:GetItemFromName(name)
	local itemId = ItemData:GetItemIdFromName(name)
	return ItemData.List[itemId]
end

function ItemData:AdjustFromCopy(p, p2, p3)
	if p3 then
		for _, class in pairs(p2.Loadout.Classes) do
			for k, v in pairs(class) do
				if v > p3 then
					class[k] = v - 1
				end
			end
		end
		return p2
	end
	local valuesByKey = {}
	local keys = {
		Assault = "Aslt",
		Medic = "Medc",
		Support = "Supt",
		Sniper = "Snpr",
	}

	for _, key in pairs(keys) do
		for k, key2 in pairs(p.Loadout.Classes[key]) do
			local entry = p.Inventory[key2][1]

			if not valuesByKey[key] then
				valuesByKey[key] = {}
			end
			valuesByKey[key][k] = entry
		end
	end

	for k, v in pairs(p2.Inventory) do
		local entry = v[1]
		for k2, value in pairs(valuesByKey) do
			for k3, v2 in pairs(value) do
				if v2 == entry then
					p2.Loadout.Classes[k2][k3] = k

					valuesByKey[k2][k3] = nil
				end
			end
		end
	end

	local DefaultData = require("@game/ServerStorage/common/DefaultData")
	local LevelInfo = require(game.ReplicatedStorage.common:WaitForChild("LevelInfo"))
	for k, value in pairs(valuesByKey) do
		if k ~= "Mods" then
			for k2, _ in pairs(value) do
				local key = DefaultData.Loadout.Classes[k][k2]
				local entry = DefaultData.Inventory[key][1]
				local _, v = LevelInfo.OwnsWeapon(p2, tostring(entry))
				p2.Loadout.Classes[k][tonumber(k2)] = tonumber(v)
			end
		end
	end

	return p2
end

ItemData.List = list

ItemData.RarityColors = {
	Stock = {
		Main = Color3.fromRGB(216, 216, 216),
		Back = Color3.fromRGB(80, 80, 80),
		Dark = Color3.fromRGB(27, 27, 27),
	},
	Typical = {
		Main = Color3.fromRGB(102, 216, 111),
		Back = Color3.fromRGB(46, 80, 57),
		Dark = Color3.fromRGB(19, 27, 22),
	},
	Unique = {
		Main = Color3.fromRGB(58, 147, 255),
		Back = Color3.fromRGB(34, 65, 80),
		Dark = Color3.fromRGB(17, 24, 27),
	},
	Rare = { Main = Color3.fromRGB(255, 153, 51), Back = Color3.fromRGB(80, 60, 38), Dark = Color3.fromRGB(27, 25, 21) },
	Mythical = {
		Main = Color3.fromRGB(144, 47, 255),
		Back = Color3.fromRGB(64, 44, 80),
		Dark = Color3.fromRGB(20, 19, 27),
	},
	Exclusive = {
		Main = Color3.fromRGB(255, 85, 88),
		Back = Color3.fromRGB(80, 0, 1),
		Dark = Color3.fromRGB(20, 19, 27),
	},
	Gamepass = {
		Main = Color3.fromRGB(161, 186, 216),
		Back = Color3.fromRGB(71, 76, 85),
		Dark = Color3.fromRGB(31, 42, 43),
	},
	Outfit = {
		Main = Color3.fromRGB(239, 255, 55),
		Back = Color3.fromRGB(47, 50, 10),
		Dark = Color3.fromRGB(22, 24, 4),
	},
	Special = {
		Main = Color3.fromRGB(0, 255, 191),
		Back = Color3.fromRGB(26, 70, 62),
		Dark = Color3.fromRGB(14, 33, 32),
	},
	Accursed = {
		Main = Color3.fromRGB(180, 0, 165),
		Back = Color3.fromRGB(65, 30, 64),
		Dark = Color3.fromRGB(22, 24, 4),
	},
}

local CrateHandler = require(script.Parent:WaitForChild("CrateHandler"))

ItemData.LootBoxes = CrateHandler.GetEnabled()

ItemData.DefaultProbabilityTable = CrateHandler.Probabilities.Default
ItemData.MythicalProbabilityTable = CrateHandler.Probabilities.Mythical
ItemData.probabilityTable = CrateHandler.Probabilities.Default

return ItemData