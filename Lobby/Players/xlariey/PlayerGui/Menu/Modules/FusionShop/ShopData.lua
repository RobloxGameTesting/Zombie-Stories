local ShopData = {}
local LobbyUIFlags = require(script.Parent.Parent.LobbyUIFlags)
local shop = LobbyUIFlags.Shop == true
local dailyShopRotation = LobbyUIFlags.DailyShopRotation == true

local Game = game or _G.game
local ReplicatedStorage = Game:GetService("ReplicatedStorage")
local Players = Game:GetService("Players")

local v
local success, result = pcall(function()
	return ReplicatedStorage.common:WaitForChild("Remotes", 5):WaitForChild("NetFunction", 5)
end)
if success then
	v = result
else
	warn("ShopData: Failed to load NetFunction")
end

local common = ReplicatedStorage.common

local LimitedBundles = require(common:WaitForChild("ZS_Shared"):WaitForChild("Data"):WaitForChild("LimitedBundles"))

local MonetizationCatalog = require(
	common:WaitForChild("ZS_Shared"):WaitForChild("Data"):WaitForChild("MonetizationCatalog")
)

local StarterPackOffer = require(common:WaitForChild("ZS_Shared"):WaitForChild("Data"):WaitForChild("StarterPackOffer"))

local function availableProducts(list)
	local result = {}
	for _, item in ipairs(list) do
		if typeof(item.ProductId) == "number" then
			table.insert(result, item)
		end
	end
	return result
end

local success2, result2 = pcall(function()
	local itemData = common:WaitForChild("ItemData", 5)
	return require(itemData)
end)

if not success2 then
	warn("ShopData: Failed to load ItemData module:", result2)
	result2 = { List = {}, RarityColors = { Stock = { Back = Color3.new(0.5, 0.5, 0.5) } } }
end

local currentPlayerData

function ShopData.SetPlayerData(playerData)
	currentPlayerData = playerData
end

function ShopData.GetStarterPackItem()
	if not LobbyUIFlags.LobbyStarterPack or not StarterPackOffer.IsActive(currentPlayerData) then
		return nil
	end

	if Players.LocalPlayer:GetAttribute("PaidRandomItemsRestricted") ~= false then
		return nil
	end

	local productId = StarterPackOffer.GetProductId()
	if not productId then
		return nil
	end

	return {
		ProductId = productId,
		Name = StarterPackOffer.Name,
		Description = StarterPackOffer.Description,
		Currency = "Robux",
		Type = "Bundle",
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
		ImageId = StarterPackOffer.ImageId,
		RemainingTime = StarterPackOffer.GetRemainingSeconds(currentPlayerData),
		TimerSeconds = true,
		StarterPackRewards = true,
		Giftable = false,
		Special = "PurpleGradient",
	}
end

local function getOutfitsLeft()
	if not currentPlayerData then
		warn("ShopData: No cached player data available for outfit calculation, returning 0")
		return 0
	end

	local keys = {}
	for key, v in pairs(result2:GetByCriteria("All", "Outfit", "Outfit")) do
		if not ShopData.OwnsWeapon(currentPlayerData, key) and v.InBoxes then
			table.insert(keys, key)
		end
	end

	return #keys
end

function ShopData.OwnsWeapon(currentPlayerData, key): boolean
	if not currentPlayerData or not key then
		return false
	end

	if currentPlayerData.Inventory then
		for _, v in pairs(currentPlayerData.Inventory) do
			if v[1] == key then
				return true
			end
		end
	end

	return false
end

local statesByName = {}
local lastTime = 0

local list
local lastTime2 = 0
local count = 0

local function invalidateFeaturedCache() -- 2 equivalent calls inferred from this helper
	list = nil
	lastTime2 = 0
	count += 1
end

local function cloneFeaturedItems(list)
	local clones = {}
	for i, item in ipairs(list) do
		clones[i] = table.clone(item)
	end
	return clones
end

local byName = {
	Featured = {
		DisplayName = "Featured Items",
		Description = "Hand-picked items available for a limited time",
		DataSource = "GetFeaturedItems",
		MaxItems = 6,
	},

	Weapons = {
		DisplayName = "Weapons",
		Description = "Primary and secondary weapons for all classes",
		DataSource = "GetWeaponItems",
		Subsections = {
			"Primary Weapons",
			"Secondary Weapons",
		},
		Filters = {
			Rarity = { "Stock", "Typical", "Unique", "Rare", "Mythical" },
			Class = { "Assault", "Medic", "Support", "Sniper" },
			Price = { Min = 0, Max = 100_000 },
		},
	},
	Outfits = {
		DisplayName = "Outfits",
		Description = "Cosmetic outfits for different classes",
		DataSource = "GetOutfitItems",
		Filters = {
			Rarity = { "Outfit" },
			Class = { "Assault", "Medic", "Support", "Sniper" },
			Price = { Min = 0, Max = 50000 },
		},
	},
	Melee = {
		DisplayName = "Melee Weapons",
		Description = "Close combat weapons and tools",
		DataSource = "GetMeleeItems",
		Filters = {
			Rarity = { "Stock", "Typical", "Unique", "Rare", "Mythical" },
			Price = { Min = 0, Max = 25000 },
		},
	},
	Gamepasses = {
		DisplayName = "Game Passes",
		Description = "Premium content and perks available for Robux",
		DataSource = "GetGamepassItems",
		Currency = "Robux",
	},

	ZBucks = {
		DisplayName = "ZBucks Packs",
		Description = "Purchase ZBucks with Robux",
		DataSource = "GetZBucksItems",
		Currency = "Robux",
	},

	Revives = {
		DisplayName = "Revives",
		Description = "Purchase extra revives for the current game",
		DataSource = "GetReviveItems",
		Currency = "Robux",
	},

	Bundles = {
		DisplayName = "Bundles",
		Description = "Premium content bundles and special collections",
		DataSource = "GetBundleItems",
		Currency = "Robux",
	},

	LootCrates = {
		DisplayName = "Loot Boxes",
		Description = "Random lootboxes with guaranteed rewards",
		DataSource = "GetLootCrateItems",
		Currency = "ZBucks",
	},
}

function ShopData.GetSectionData(name)
	local now = tick()

	local duration = 30
	if name == "Bundles" or name == "Featured" then
		duration = 5
	end

	if statesByName[name] and duration > now - lastTime then
		return statesByName[name]
	end

	local entry = byName[name]
	if not entry then
		warn("Unknown section: " .. tostring(name))
		return nil
	end

	local state = {
		Name = name,
		DisplayName = entry.DisplayName,
		Description = entry.Description,
		Currency = entry.Currency,
		Items = {},
		Subsections = {},
		Filters = entry.Filters,
		MaxItems = entry.MaxItems,
	}

	local shopData = ShopData[entry.DataSource]
	if shopData then
		local success, result = pcall(shopData)
		if success then
			state.Items = result or {}
		else
			warn("ShopData: Error calling data source function", entry.DataSource, ":", result)
			state.Items = {}
		end
	else
		warn("ShopData: Data source function not found:", entry.DataSource)
		state.Items = {}
	end

	if entry.Subsections then
		state.Subsections = ShopData.OrganizeIntoSubsections(state.Items, entry.Subsections, name)
	end

	if name == "Featured" then
		state.Timer = ShopData.GetFeaturedTimer()
	end

	statesByName[name] = state
	lastTime = now

	return state
end

function ShopData.GetFeaturedItems()
	local now = tick()
	if list and now - lastTime2 < 5 then
		return cloneFeaturedItems(list)
	end
	local thisCount = count

	if not result2 or not result2.List then
		warn("ShopData: Items module not available for GetFeaturedItems")
		return {}
	end

	if not v then
		warn("ShopData: NetFunction not available for GetFeaturedItems")
		return {}
	end

	local list2 = {}

	local success, result, v2, v3 = pcall(function()
		return v:InvokeServer("GetFeaturedNew")
	end)

	if success and result and #result > 0 then
		local v4 = tonumber(v2)
		if not v4 then
			local v5 = tonumber(v3) or tonumber(result[1] and result[1].remainingTime)
			if v5 then
				v4 = workspace:GetServerTimeNow() + v5
			end
		end
		ShopData._featuredResetsAt = if dailyShopRotation then v4 else nil

		for _, v5 in ipairs(result) do
			local item = result2.List[v5.itemId]
			if item then
				table.insert(list2, {
					ItemId = v5.itemId,
					Name = item.Name,
					Description = item.Description,
					Rarity = v5.rarity or item.Rarity,
					Price = tonumber(item.Price) or 0,
					Currency = "ZBucks",
					Type = "Featured",
					Slot = item.Slot,
					ClassAccess = item.ClassAccess,
					RemainingTime = v5.remainingTime,
					ResetsAt = if dailyShopRotation then v4 else nil,
				})
			end
		end
	else
		local v4, v5, remainingTime

		if ShopData._tempCache and ShopData._tempCache.legacyFeaturedData then
			local legacyFeaturedData = ShopData._tempCache.legacyFeaturedData
			v4 = legacyFeaturedData.itemId1
			v5 = legacyFeaturedData.itemId2
			remainingTime = legacyFeaturedData.remainingTime
		else
			local success3
			success3, v4, v5, remainingTime = pcall(function()
				return v:InvokeServer("GetFeatured")
			end)
		end

		if v4 and v5 then
			local number = tonumber(remainingTime)
			local endTime
			if number then
				endTime = workspace:GetServerTimeNow() + number
			end
			ShopData._featuredResetsAt = if dailyShopRotation then endTime else nil
			for _, itemId in ipairs({ v4, v5 }) do
				local item = result2.List[itemId]
				if item then
					table.insert(list2, {
						ItemId = itemId,
						Name = item.Name,
						Description = item.Description,
						Rarity = item.Rarity,
						Price = tonumber(item.Price) or 0,
						Currency = "ZBucks",
						Type = "Featured",
						Slot = item.Slot,
						ClassAccess = item.ClassAccess,
						RemainingTime = remainingTime,
						ResetsAt = if dailyShopRotation then endTime else nil,
					})
				end
			end
		end
	end

	if #list2 == 0 then
		local list3 = {
			{
				ItemId = "fallback1",
				Name = "Shop Item",
				Description = "Sample shop item",
				Rarity = "Stock",
				Price = 1000,
				Currency = "ZBucks",
				Type = "Featured",
				Slot = "Primary",
				ClassAccess = "All",
				RemainingTime = 3600,
			},
		}
		return cloneFeaturedItems(list3)
	end

	if thisCount == count then
		list = list2
		lastTime2 = tick()
	end
	return cloneFeaturedItems(list2)
end

function ShopData.GetWeaponItems()
	local weaponItems = {}

	for itemId, item in pairs(result2.List) do
		if item.Slot ~= "Primary" and item.Slot ~= "Secondary" then
			continue
		end
		if
			item.Rarity ~= "Gamepass"
			and item.Rarity ~= "Stock"
			and item.InBoxes == "TRUE"
			and tonumber(item.Price) > 0
		then
			table.insert(weaponItems, {
				ItemId = itemId,
				Name = item.Name,
				Description = item.Description,
				Rarity = item.Rarity,
				Price = tonumber(item.Price) or 0,
				Currency = "ZBucks",
				Type = "Weapon",
				Slot = item.Slot,
				ClassAccess = item.ClassAccess,
				BaseWeaponId = item.BaseWeaponId,
			})
		end
	end

	table.sort(weaponItems, function(a, b)
		return a.Price < b.Price
	end)

	return weaponItems
end

function ShopData.GetOutfitItems()
	local outfitItems = {}

	for itemId, item in pairs(result2.List) do
		if item.Slot == "Outfit" and item.Rarity == "Outfit" and tonumber(item.Price) > 0 then
			table.insert(outfitItems, {
				ItemId = itemId,
				Name = item.Name,
				Description = item.Description,
				Rarity = item.Rarity,
				Price = tonumber(item.Price) or 0,
				Currency = "ZBucks",
				Type = "Outfit",
				Slot = item.Slot,
				ClassAccess = item.ClassAccess,
				HasHats = item.HasHats == "TRUE",
			})
		end
	end

	table.sort(outfitItems, function(a, b)
		return a.Price < b.Price
	end)

	return outfitItems
end

function ShopData.GetMeleeItems()
	local meleeItems = {}

	for itemId, item in pairs(result2.List) do
		if
			item.Slot == "Melee"
			and item.Rarity ~= "Gamepass"
			and item.Rarity ~= "Stock"
			and item.InBoxes == "TRUE"
			and tonumber(item.Price) > 0
		then
			table.insert(meleeItems, {
				ItemId = itemId,
				Name = item.Name,
				Description = item.Description,
				Rarity = item.Rarity,
				Price = tonumber(item.Price) or 0,
				Currency = "ZBucks",
				Type = "Melee",
				Slot = item.Slot,
				ClassAccess = item.ClassAccess,
				BaseWeaponId = item.BaseWeaponId,
			})
		end
	end

	table.sort(meleeItems, function(a, b)
		return a.Price < b.Price
	end)

	return meleeItems
end

local function getRevivePlusItem()
	return {
		ProductId = MonetizationCatalog.GetPassForPreview("RevivePlus"),
		GiftProductId = MonetizationCatalog.GetGiftProduct("RevivePlus"),
		Name = "RevivePlus",
		Description = "An AED that allows you to have 1 free revive a game.",
		Price = "399 Robux",
		Currency = "Robux",
		Type = "Gamepass",
		ImageId = 74987541515085,
	}
end

function ShopData.GetGamepassItems()
	local list = {
		getRevivePlusItem(),
		{
			ProductId = MonetizationCatalog.GetPassForPreview("NightVision"),
			GiftProductId = MonetizationCatalog.GetGiftProduct("NightVision"),
			Name = "Night Vision",
			Description = "Handy dandy pair of night vision goggles that helps you see in the dark.",
			Price = "49 Robux",
			Currency = "Robux",
			Type = "Gamepass",
			ImageId = 121124368009733,
		},
	}
	return availableProducts(list)
end

function ShopData.GetZBucksItems()
	local list = {
		{
			ProductId = MonetizationCatalog.GetProductForPreview("ZBucks1000"),
			Name = "ZBucks Starter",
			ZBucksAmount = 1000,
			Price = 95,
			RobuxPrice = 95,
			Currency = "Robux",
			Type = "ZBucks",
			Tier = "Tier1",
		},
		{
			ProductId = MonetizationCatalog.GetProductForPreview("ZBucks3300"),
			Name = "ZBucks Pack",
			ZBucksAmount = if shop then 3300 else 3000,
			Price = 295,
			RobuxPrice = 295,
			Currency = "Robux",
			Type = "ZBucks",
			BonusPercent = 10,
			Tier = "Tier2",
		},
		{
			ProductId = MonetizationCatalog.GetProductForPreview("ZBucks9200"),
			Name = "ZBucks Bundle",
			ZBucksAmount = if shop then 9200 else 8000,
			Price = 795,
			RobuxPrice = 795,
			Currency = "Robux",
			Type = "ZBucks",
			BonusPercent = 15,
			Tier = "Tier3",
		},
		{
			ProductId = MonetizationCatalog.GetProductForPreview("ZBucks24000"),
			Name = "ZBucks Mega",
			ZBucksAmount = if shop then 24000 else 20000,
			Price = 1995,
			RobuxPrice = 1995,
			Currency = "Robux",
			Type = "ZBucks",
			BonusPercent = 20,
			Tier = "Tier4",
		},
		{
			ProductId = MonetizationCatalog.GetProductForPreview("ZBucks58500"),
			Name = "ZBucks Ultimate",
			ZBucksAmount = if shop then 58500 else 45000,
			Price = 4495,
			RobuxPrice = 4495,
			Currency = "Robux",
			Type = "ZBucks",
			BonusPercent = 30,
			Tier = "Tier5",
		},
	}
	return availableProducts(list)
end

local function passBundle(p, state) -- 6 equivalent calls inferred from this helper
	state.GiftProductId = MonetizationCatalog.GetGiftProduct(p)
	state.ProductId = MonetizationCatalog.GetBundleProduct(p)
	state.IsDeveloperProduct = true
	state.ProductType = "DeveloperProduct"
	return state
end

function ShopData.GetBundleItems()
	local bundleItems = {}
	local now = os.time()
	local starterPackItem = ShopData.GetStarterPackItem()
	if starterPackItem then
		table.insert(bundleItems, starterPackItem)
	end

	for _, shopEntry in ipairs(LimitedBundles.GetShopEntries()) do
		if not shopEntry.EndTimestamp or now < shopEntry.EndTimestamp then
			table.insert(bundleItems, shopEntry)
		end
	end

	local list = {
		passBundle("Axiom", { -- inferred equivalent call
			Name = "Axiom Premium Bundle",
			Description = [[
Items included:
-Axiom AS VAL [ASSAULT] [TRADEABLE]
-Axiom RSH-12 [ASSAULT] [TRADEABLE]
-Axiom M9 Bayonet [ALL CLASSES] [TRADEABLE]
-2,000 Z$]],
			Price = "599 Robux",
			Currency = "Robux",
			Type = "Bundle",
			ImageId = 133674301718487,
			Special = "PurpleGradient",
		}),
		passBundle("FadeSet", { -- inferred equivalent call
			Name = "Fade Set",
			Description = [[
Items included:
-Fade GM6 [SNIPER] [TRADEABLE]
-Fade M1014 [MEDIC, SUPPORT] [TRADEABLE]
-Fade G17 [ALL CLASSES] [TRADEABLE]
-Fade M9 Bayonet [ALL CLASSES] [TRADEABLE]
-Fade Hatchet [ALL CLASSES] [TRADEABLE]
-2,000 Z$]],
			Price = "699 Robux",
			Currency = "Robux",
			Type = "Bundle",
			ImageId = 99971941161308,
		}),

		passBundle("DarkOps", { -- inferred equivalent call
			Name = "Dark Ops Pack",
			Description = [[
Items included:
-Dark Ops Assassin Uniform [ALL CLASSES] [TRADEABLE]
-Dark Ops Infantry Uniform [ALL CLASSES] [TRADEABLE]
-Dark Ops Shock Trooper Uniform [ALL CLASSES] [TRADEABLE]
-Dark Ops MP7A2 [ASSAULT, MEDIC, SUPPORT] [TRADEABLE]
-Dark Ops CZ 75 [ALL CLASSES] [TRADEABLE]
-Dark Ops M9 Bayonet [ALL CLASSES] [TRADEABLE]
-1,500 Z$]],
			Price = "499 Robux",
			Currency = "Robux",
			Type = "Bundle",
			ImageId = 128052455873040,
		}),
		passBundle("Wasteland", { -- inferred equivalent call
			Name = "Wasteland Pack",
			Description = [[
Items included:
-Nuclear Hazmat Suit [ALL CLASSES] [TRADEABLE]
-Wasteland AK-47 [ASSAULT] [TRADEABLE]
-Wasteland M1 Carbine [SNIPER] [TRADEABLE]
-2,000 Z$]],
			Price = "299 Robux",
			Currency = "Robux",
			Type = "Bundle",
			ImageId = 98298014255178,
		}),
		passBundle("PinkPack", { -- inferred equivalent call
			Name = "Pink Pack",
			Description = [[
Items included:
-Pink version of all original outfits! [TRADEABLE]
-Pink Thompson [SUPPORT, MEDIC] [TRADEABLE]
-Pink M1 Carbine [SNIPER] [TRADEABLE]
-Pink M4 Carbine [ASSAULT] [TRADEABLE]
-Pink M9 [ALL CLASSES] [TRADEABLE]
-Pink Machete [ALL CLASSES] [TRADEABLE]
-1,500 Z$]],
			Price = "499 Robux",
			Currency = "Robux",
			Type = "Bundle",
			ImageId = 113146272717191,
		}),
		passBundle("GhilliePack", { -- inferred equivalent call
			Name = "Ghillie Suit Pack",
			Description = [[
Items included:
-Ghillie M14 EBR [SNIPER] [TRADEABLE]
-Ghillie Suit [SNIPER] [TRADEABLE]
-2,000 Z$]],
			Price = "299 Robux",
			Currency = "Robux",
			Type = "Bundle",
			ImageId = 124483143454678,
		}),
	}

	for _, bundleItem in ipairs(availableProducts(list)) do
		table.insert(bundleItems, bundleItem)
	end

	for _, bundleItem in ipairs(bundleItems) do
		if bundleItem.EndTimestamp then
			local timeLeft = bundleItem.EndTimestamp - now
			bundleItem.RemainingTime = math.max(0, timeLeft)
			bundleItem.IsAvailable = timeLeft > 0
		end
	end

	return bundleItems
end

function ShopData.GetLootCrateItems()
	local list = {
		{
			id = "Cyberpunk",
			description = "Contains Cyberpunk themed weapon skins",
			imageId = "rbxassetid://85173607578751",
		},
		{
			id = "Arcade",
			description = "Contains arcade-style weapons and items",
			imageId = "rbxassetid://74786715491271",
		},
		{
			id = "Primary",
			description = "Contains primary weapons of various rarities",
			imageId = "rbxassetid://72839976474351",
		},
		{
			id = "MythicalPrimary",
			description = "Contains primary weapons with boosted rare and mythical odds",
			imageId = "rbxassetid://79087028007940",
		},
		{
			id = "Secondary",
			description = "Contains secondary weapons and sidearms",
			imageId = "rbxassetid://80110776180934",
		},
		{
			id = "MythicalSecondary",
			description = "Contains secondary weapons with boosted rare and mythical odds",
			imageId = "rbxassetid://81696562116264",
		},
		{
			id = "Melee",
			description = "Contains melee weapons and tools",
			imageId = "rbxassetid://112880363964063",
		},
		{
			id = "MythicalMelee",
			description = "Contains melee weapons with boosted rare and mythical odds",
			imageId = "rbxassetid://94501769745526",
		},
		{
			id = "Outfit",
			description = "Contains outfit pieces and cosmetics",
			imageId = "rbxassetid://132639764670163",
			dynamicName = function(name): string
				local outfitsLeft = getOutfitsLeft()
				return string.format("%s [%d LEFT]", name, outfitsLeft)
			end,
		},
	}

	local lootCrateItems = {}

	for _, item in ipairs(list) do
		local lootBox = result2.LootBoxes and result2.LootBoxes[item.id]
		if lootBox then
			local name = string.gsub(lootBox.DisplayName or item.id .. " Loot Box", "Lootbox", "Loot Box")
			local lootCrateItem = {
				CrateId = item.id,
				Name = name,
				Description = item.description,
				Price = lootBox.Price,
				Currency = lootBox.Currency or "ZBucks",
				Type = "LootCrate",
				ImageId = item.imageId or lootBox.ImageId or "rbxassetid://72839976474351",
				Tier = lootBox.Tier,
				Slot = lootBox.Slot,
				IsLimited = lootBox.IsLimited,
				EndTimestamp = lootBox.EndTimestamp,
				ProbabilityTable = lootBox.ProbabilityTable or result2.probabilityTable,
			}
			if lootCrateItem.Currency == "Robux" then
				lootCrateItem.ProductId = MonetizationCatalog.GetProductForPreview(lootBox.ProductKey)
				lootCrateItem.MultiProductId = MonetizationCatalog.GetProductForPreview(lootBox.ProductKeyMulti)
				lootCrateItem.IsDeveloperProduct = true
				lootCrateItem.ProductType = "DeveloperProduct"
				if
					not lootCrateItem.ProductId
					or Players.LocalPlayer:GetAttribute("PaidRandomItemsRestricted") ~= false
				then
					continue
				end
			end

			if item.id == "Outfit" then
				function lootCrateItem.Name()
					return item.dynamicName(name)
				end
				lootCrateItem.DisableWhenEmpty = true
				function lootCrateItem.OutfitsLeft()
					return getOutfitsLeft()
				end
			end

			table.insert(lootCrateItems, lootCrateItem)
		else
			warn("ShopData: Missing lootbox configuration for", item.id)
		end
	end

	for _, lootCrateItem in ipairs(lootCrateItems) do
		if type(lootCrateItem.Name) == "function" then
			local success, result = pcall(lootCrateItem.Name)
			if success then
				lootCrateItem.Name = result
			else
				warn("ShopData: Error resolving dynamic name for crate:", lootCrateItem.CrateId)
				lootCrateItem.Name = lootCrateItem.CrateId .. " Loot Box"
			end
		end

		if lootCrateItem.CrateId == "Outfit" and lootCrateItem.DisableWhenEmpty then
			lootCrateItem.IsDisabled = getOutfitsLeft() <= 0
		end

		local freeCrateCounts = ShopData._tempCache and ShopData._tempCache.freeCratesData
			or currentPlayerData and currentPlayerData.FreeCrates
		if lootCrateItem.Currency == "Robux" then
			lootCrateItem.IsFree = false
			lootCrateItem.FreeCrateCount = 0
			lootCrateItem.PriceText = nil
			lootCrateItem.ButtonText = nil
		elseif
			freeCrateCounts
			and freeCrateCounts[lootCrateItem.CrateId]
			and freeCrateCounts[lootCrateItem.CrateId] > 0
		then
			lootCrateItem.IsFree = true
			lootCrateItem.FreeCrateCount = freeCrateCounts[lootCrateItem.CrateId]
			lootCrateItem.PriceText = "OPEN (" .. freeCrateCounts[lootCrateItem.CrateId] .. ")"
			lootCrateItem.ButtonText = "OPEN"
		else
			lootCrateItem.IsFree = false
			lootCrateItem.FreeCrateCount = 0

			local text
			if _G.commaFormatNumber then
				text = _G.commaFormatNumber(lootCrateItem.Price) .. " Z$"
			else
				text = lootCrateItem.Price .. " Z$"
			end

			lootCrateItem.PriceText = text
			lootCrateItem.ButtonText = text
		end
	end

	return lootCrateItems
end

function ShopData.GetReviveItems()
	local list = {
		{
			ItemId = "revive_single",
			ProductId = MonetizationCatalog.GetProductForPreview("Revive1"),
			Name = "+1 Revive",
			Description = "Get back in the action instantly",
			ReviveCount = 1,
			Price = "35 Robux",
			Currency = "Robux",
			Type = "Revive",
			ImageId = 6946649101,
		},
		{
			ItemId = "revive_triple",
			ProductId = MonetizationCatalog.GetProductForPreview("Revive3"),
			Name = "+3 Revives",
			Description = "Three chances to get back in the fight",
			ReviveCount = 3,
			Price = "80 Robux",
			Currency = "Robux",
			Type = "Revive",
			ImageId = 6946649101,
		},
	}

	return availableProducts(list)
end

function ShopData.GetRevivePageItems()
	local reviveItems = ShopData.GetReviveItems()
	table.insert(reviveItems, getRevivePlusItem())
	return availableProducts(reviveItems)
end

function ShopData.OrganizeIntoSubsections(list, _, name)
	local v = ({})

	if name == "Weapons" then
		v["Primary Weapons"] = {}
		v["Secondary Weapons"] = {}

		for _, item in ipairs(list) do
			if item.Slot == "Primary" then
				table.insert(v["Primary Weapons"], item)
			elseif item.Slot == "Secondary" then
				table.insert(v["Secondary Weapons"], item)
			end
		end
	end

	return v
end

function ShopData.GetFeaturedTimer()
	local remainingTime = 300
	if ShopData._tempCache and ShopData._tempCache.legacyFeaturedData then
		remainingTime = ShopData._tempCache.legacyFeaturedData.remainingTime or 300
	end

	local featuredResetsAt = ShopData._featuredResetsAt
	return {
		get = function()
			if featuredResetsAt then
				return math.max(0, featuredResetsAt - workspace:GetServerTimeNow())
			end
			return remainingTime
		end,
	}
end

function ShopData.FilterItems(list, data)
	if not data then
		return list
	end

	local result = {}

	for _, item in ipairs(list) do
		local flag = true

		if data.Rarity and not table.find(data.Rarity, item.Rarity) then
			flag = false
		end

		if data.Price and (item.Price < data.Price.Min or item.Price > data.Price.Max) then
			flag = false
		end

		if data.Class and item.ClassAccess then
			local found = false
			for _, v in ipairs(data.Class) do
				local classIndex = ShopData.GetClassIndex(v)
				if classIndex and string.sub(item.ClassAccess, classIndex, classIndex) == "1" then
					found = true
					break
				end
			end
			if not found then
				flag = false
			end
		end

		if flag then
			table.insert(result, item)
		end
	end

	return result
end

function ShopData.GetClassIndex(key)
	local dict = {
		Assault = 1,
		Medic = 2,
		Support = 3,
		Sniper = 4,
	}
	return dict[key]
end

function ShopData.GetRemainingTime(endTimestamp): number?
	if not endTimestamp then
		return nil
	end

	local now = os.time()
	local timeLeft = endTimestamp - now

	return math.max(0, timeLeft)
end

function ShopData.IsItemAvailable(p): boolean
	if not p.EndTimestamp then
		return true
	end

	local remainingTime = ShopData.GetRemainingTime(p.EndTimestamp)
	return remainingTime > 0
end

function ShopData.FormatRemainingTime(seconds): string
	if not seconds or seconds <= 0 then
		return "EXPIRED"
	end

	local days = math.floor(seconds / 86400)
	local hours = math.floor(seconds % 86400 / 3600)
	local minutes = math.floor(seconds % 3600 / 60)
	local remainder = seconds % 60

	if days > 0 then
		return string.format("%dd %02dh %02dm", days, hours, minutes)
	elseif hours > 0 then
		return string.format("%02dh %02dm %02ds", hours, minutes, remainder)
	elseif minutes > 0 then
		return string.format("%02dm %02ds", minutes, remainder)
	end
	return string.format("%02ds", remainder)
end

function ShopData.ClearCache(key: string?)
	if key then
		statesByName[key] = nil
	else
		statesByName = {}
	end
	if key == "Featured" or not key then
		invalidateFeaturedCache() -- inferred equivalent call
	end
	lastTime = 0
end

function ShopData.UpdateTimerData(kind: string?)
	if kind == "Bundles" or not kind then
		statesByName.Bundles = nil
	end
	if kind == "Featured" or not kind then
		statesByName.Featured = nil
		invalidateFeaturedCache() -- inferred equivalent call
	end
	lastTime = 0
end

function ShopData.UpdateFromServer(player)
	if player.FeaturedItems then
		statesByName.Featured = nil
	end

	if player.PlayerData then
	end
end

function ShopData.GetAvailableSections()
	local availableSections = {}
	for availableSection, _ in pairs(byName) do
		table.insert(availableSections, availableSection)
	end
	table.sort(availableSections)
	return availableSections
end

function ShopData.SearchItems(text)
	local items = {}
	local pattern = string.lower(text)

	for k, _ in pairs(byName) do
		local sectionData = ShopData.GetSectionData(k)
		if sectionData and sectionData.Items then
			for _, item in ipairs(sectionData.Items) do
				if
					string.find(string.lower(item.Name), pattern)
					or item.Description and string.find(string.lower(item.Description), pattern)
				then
					table.insert(items, item)
				end
			end
		end
	end

	return items
end

function ShopData.UpdateFeaturedItems(itemId1, itemId2, remainingTime)
	ShopData.ClearCache("Featured")
	if dailyShopRotation then
		if ShopData._tempCache then
			ShopData._tempCache.legacyFeaturedData = nil
		end
		return
	end

	local legacyFeaturedData = {
		itemId1 = itemId1,
		itemId2 = itemId2,
		remainingTime = remainingTime,
	}

	if not ShopData._tempCache then
		ShopData._tempCache = {}
	end
	ShopData._tempCache.legacyFeaturedData = legacyFeaturedData
end

function ShopData.UpdateFreeCrates(freeCratesData)
	statesByName.LootCrates = nil

	if not ShopData._tempCache then
		ShopData._tempCache = {}
	end
	ShopData._tempCache.freeCratesData = freeCratesData
end

return ShopData