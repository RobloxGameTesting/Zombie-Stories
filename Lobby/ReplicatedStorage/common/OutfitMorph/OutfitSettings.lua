local ItemData = require(script.Parent.Parent:WaitForChild("ItemData"))

local OutfitSettings = {}

OutfitSettings.HATS_BIT = 1
OutfitSettings.FORCE_BIT = 2
OutfitSettings.EXPLICIT_BIT = 3

local function readBit(dict, bit): number -- 7 equivalent calls inferred from this helper
	if type(dict) ~= "table" then
		return 0
	end

	local entry = dict[bit]
	if entry == nil then
		entry = dict[tostring(bit)]
	end

	return if entry == 1 then 1 else 0
end

function OutfitSettings.Resolve(p, p2, p3)
	local forceOutfit = readBit(p, OutfitSettings.EXPLICIT_BIT) ~= 1 or readBit(p, OutfitSettings.FORCE_BIT) == 1 -- inferred equivalent call

	if p3 and p3.ForceOutfit ~= nil then
		forceOutfit = p3.ForceOutfit == true
	end

	local v = readBit(p, OutfitSettings.HATS_BIT) ~= 1 -- inferred equivalent call
	local item = p2 ~= nil and ItemData.List[tostring(p2)] or nil
	if item and item.HasHats == false then
		v = false
	end

	v = forceOutfit and v

	return {
		ForceOutfit = forceOutfit,
		UseOutfitHats = v,
		HatsToggleOn = v,
		HatsToggleVisible = forceOutfit and (item == nil or item.HasHats ~= false),
	}
end

function OutfitSettings.ResolveForClass(p, key, p2)
	local loadout = p and p.Loadout
	local classes = loadout and loadout.Classes
	local class = classes and classes[key]
	local key2 = class and class[4]
	local v = key2 and p.Inventory and p.Inventory[key2]
	local v2 = v and v[1] or nil
	local text = v2 ~= nil and tostring(v2) or nil
	local outfitMod = text and loadout.OutfitMods and loadout.OutfitMods[text] or nil

	return OutfitSettings.Resolve(outfitMod, text, p2), text
end

function OutfitSettings.NextValue(p, p2)
	if p2 == OutfitSettings.FORCE_BIT then
		return if OutfitSettings.Resolve(p, nil).ForceOutfit then 0 else 1
	elseif p2 == OutfitSettings.HATS_BIT then
		if readBit(p, OutfitSettings.HATS_BIT) == 1 then -- inferred equivalent call
			return 0
		end

		return 1
	end

	error("Invalid outfit mod type", 2)
end

function OutfitSettings.WriteBit(p, key, value)
	if key ~= OutfitSettings.HATS_BIT and key ~= OutfitSettings.FORCE_BIT then
		error("Invalid outfit mod type", 2)
	end

	local list = {
		readBit(p, OutfitSettings.HATS_BIT), -- inferred equivalent call
		readBit(p, OutfitSettings.FORCE_BIT), -- inferred equivalent call
		readBit(p, OutfitSettings.EXPLICIT_BIT), -- inferred equivalent call
	}
	list[key] = if value == 1 then 1 else 0
	if key == OutfitSettings.FORCE_BIT then
		list[OutfitSettings.EXPLICIT_BIT] = 1
	end

	return list
end

function OutfitSettings.IsValidWrite(p, value): boolean
	return (p == OutfitSettings.HATS_BIT or p == OutfitSettings.FORCE_BIT)
		and type(value) == "number"
		and (value == 0 or value == 1)
end

return table.freeze(OutfitSettings)