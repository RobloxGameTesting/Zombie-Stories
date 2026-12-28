local ShopPages = {}

ShopPages.Order = { "Home", "Daily", "Bundles", "Crates", "Gamepasses", "ZBucks", "Revives" }

ShopPages.Registry = {
	Home = { Title = "HOME", CardHeight = 210 },
	Daily = { Title = "DAILY", DataSource = "GetFeaturedItems", CardHeight = 290 },
	Bundles = { Title = "BUNDLES", DataSource = "GetBundleItems", CardHeight = 290 },
	Crates = { Title = "LOOT BOXES", DataSource = "GetLootCrateItems", CardHeight = 260 },
	Gamepasses = { Title = "GAMEPASSES", DataSource = "GetGamepassItems", CardHeight = 210 },
	ZBucks = { Title = "ZBUCKS", DataSource = "GetZBucksItems", CardHeight = 210 },
	Revives = { Title = "REVIVES", DataSource = "GetRevivePageItems", CardHeight = 210, Secondary = true },
}

local dict = {
	Featured = "Daily",
	Bundles = "Bundles",
	LootCrates = "Crates",
	Gamepasses = "Gamepasses",
	ZBucks = "ZBucks",
}

function ShopPages.Resolve(key)
	if ShopPages.Registry[key] then
		return key
	end
	return dict[key] or "Home"
end

function ShopPages.GetItems(key: string, data)
	if key == "Home" then
		local bundleItems = data.GetBundleItems()
		local zBucksItems = data.GetZBucksItems()
		local lootCrateItems = data.GetLootCrateItems()
		local starterPackItem = data.GetStarterPackItem and data.GetStarterPackItem()
		for _, bundleItem in ipairs(bundleItems) do
			if
				not starterPackItem
				and bundleItem.IsAvailable ~= false
				and (bundleItem.IsDeveloperProduct or bundleItem.ProductType == "DeveloperProduct")
			then
				starterPackItem = table.clone(bundleItem)
				break
			end
		end
		local v = starterPackItem or bundleItems[1] and table.clone(bundleItems[1])
		if v then
			v.HomeHero = true
		end
		local clone
		local now = os.time()
		for _, bundleItem in ipairs(bundleItems) do
			if
				bundleItem.EndTimestamp
				and now < bundleItem.EndTimestamp
				and bundleItem.IsAvailable ~= false
				and (not v or bundleItem.ProductId ~= v.ProductId)
			then
				clone = table.clone(bundleItem)
				break
			end
		end
		local result = {}
		local list = { v, clone, zBucksItems[1], lootCrateItems[1] }
		for i = 1, 4 do
			local item = list[i]
			if item then
				table.insert(result, item)
			end
		end
		return result
	end

	local dataSource = ShopPages.Registry[key].DataSource
	return dataSource and data[dataSource]() or {}
end

return ShopPages