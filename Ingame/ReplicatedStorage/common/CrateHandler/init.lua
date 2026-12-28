local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LevelInfo = require(ReplicatedStorage.common:WaitForChild("LevelInfo"))
local Probabilities = require(script:WaitForChild("Probabilities"))

local ItemData
local function getItems() -- 2 equivalent calls inferred from this helper
	if not ItemData then
		ItemData = require(ReplicatedStorage.common:WaitForChild("ItemData"))
	end
	return ItemData
end

local isStudio = RunService:IsStudio()

local slotSet = {
	Primary = true,
	Secondary = true,
	Melee = true,
	Outfit = true,
}

local CrateHandler = {}

local crates = {}
local modulesByCrateId = {}
local dict = {}
local dict2 = {}

local function loadCrates()
	for _, moduleScript in ipairs(script:WaitForChild("Crates"):GetChildren()) do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local module = require(moduleScript)
		local crateId = module.CrateId or moduleScript.Name

		if crates[crateId] then
			warn(("CrateHandler: duplicate CrateId '%s' declared by %s"):format(crateId, moduleScript.Name))
		else
			module.CrateId = crateId
			if module.Enabled == nil then
				module.Enabled = true
			end

			crates[crateId] = module
			if module.Enabled then
				modulesByCrateId[crateId] = module
			end
		end
	end
end

local function resolveItems(key, options)
	local entry = dict[key]
	if entry then
		return entry
	end

	local crate = crates[key]
	if not crate then
		return table.freeze({})
	end

	local v

	if crate.SharesPoolWith then
		options = options or {}
		if options[key] then
			warn(("CrateHandler: SharesPoolWith cycle reached '%s'"):format(key))
			v = table.freeze({})
		else
			options[key] = true
			if crates[crate.SharesPoolWith] then
				v = resolveItems(crate.SharesPoolWith, options)
			else
				warn(
					("CrateHandler: '%s' shares a pool with unknown crate '%s'"):format(
						key,
						tostring(crate.SharesPoolWith)
					)
				)
				v = table.freeze({})
			end
		end
	else
		v = table.freeze(table.clone(crate.Items or {}))
	end

	dict[key] = v
	return v
end

local function bucketByRarity(key)
	local entry = dict2[key]
	if entry then
		return entry
	end

	local list = getItems().List -- inferred equivalent call
	local v = {}
	for _, item in ipairs(resolveItems(key)) do
		local item2 = list[item]
		if not item2 then
			continue
		end
		local list2 = v[item2.Rarity]
		if not list2 then
			list2 = {}
			v[item2.Rarity] = list2
		end
		table.insert(list2, item)
	end

	for k, v2 in pairs(v) do
		v[k] = table.freeze(v2)
	end

	v = table.freeze(v)
	dict2[key] = v
	return v
end

local function validate()
	local list = getItems().List -- inferred equivalent call

	for k, crate in pairs(crates) do
		if crate.SharesPoolWith and crate.Items then
			warn(("CrateHandler: '%s' declares both Items and SharesPoolWith; Items is ignored"):format(k))
		end

		local set = {}
		for _, item in ipairs(crate.Items or {}) do
			local item2 = list[item]
			if item2 then
				if set[item] then
					warn(("CrateHandler: '%s' lists item '%s' (%s) more than once"):format(k, item, item2.Name))
				end
				set[item] = true

				if item2.Inactive then
					warn(("CrateHandler: '%s' lists inactive item '%s' (%s)"):format(k, item, item2.Name))
				end
				if slotSet[crate.Slot] and item2.Slot ~= crate.Slot then
					warn(
						("CrateHandler: '%s' is a %s crate but lists '%s' (%s), a %s item"):format(
							k,
							crate.Slot,
							item,
							item2.Name,
							tostring(item2.Slot)
						)
					)
				end
			else
				warn(("CrateHandler: '%s' lists unknown item id '%s'"):format(k, tostring(item)))
			end
		end

		local result = bucketByRarity(k)
		for k2, probability in pairs(crate.ProbabilityTable or {}) do
			if probability > 0 and not result[k2] then
				warn(
					("CrateHandler: '%s' rolls %s at %d%% but has no %s items"):format(k, k2, probability, k2)
				)
			end
		end
	end
end

loadCrates()
if isStudio then
	task.defer(validate)
end

CrateHandler.Crates = crates
CrateHandler.Probabilities = Probabilities

function CrateHandler.Get(key)
	return crates[key]
end

function CrateHandler.IsEnabled(key): boolean
	local crate = crates[key]
	return crate ~= nil and crate.Enabled == true
end

function CrateHandler.GetEnabled()
	return modulesByCrateId
end

function CrateHandler.GetItems(p)
	return resolveItems(p)
end

function CrateHandler.GetItemsByRarity(key, rarity)
	local result = bucketByRarity(key)
	if rarity == nil or rarity == "All" then
		return resolveItems(key)
	end
	return result[rarity] or table.freeze({})
end

function CrateHandler.ChooseRarity(key, object: Random?)
	local crate = crates[key]
	if not crate or not crate.ProbabilityTable then
		return nil
	end

	object = object or Random.new()
	local integer = object:NextInteger(1, 100)
	local sum = 0
	for k, probability in pairs(crate.ProbabilityTable) do
		sum += probability
		if sum >= integer then
			return k
		end
	end
	return nil
end

function CrateHandler.BuildPool(key, rarity, p)
	local crate = crates[key]
	if not crate then
		return {}
	end

	local items = CrateHandler.GetItemsByRarity(key, rarity)
	if not crate.ExcludeOwned or not p then
		return table.clone(items)
	end

	local result = {}
	for _, item in ipairs(items) do
		if not LevelInfo.OwnsWeapon(p, item) then
			table.insert(result, item)
		end
	end
	return result
end

function CrateHandler.Roll(p, object: Random?, p2)
	object = object or Random.new()

	local rarity = CrateHandler.ChooseRarity(p, object)
	if not rarity then
		return nil, nil
	end

	local pool = CrateHandler.BuildPool(p, rarity, p2)
	if #pool == 0 then
		return nil, rarity
	end

	return pool[object:NextInteger(1, #pool)], rarity
end

return CrateHandler