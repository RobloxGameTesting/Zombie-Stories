local LimitedBundles = {}
local MonetizationCatalog = require(script.Parent.MonetizationCatalog)

local limitedBundleProduct = MonetizationCatalog.GetLimitedBundleProduct("ColonialWinchester")
local limitedBundleProduct2 = MonetizationCatalog.GetLimitedBundleProduct("FrontierMinuteman")

local limitedBundleProduct3 = MonetizationCatalog.GetLimitedBundleProduct("DesolateGaze")

local limitedBundleProduct4 = MonetizationCatalog.GetLimitedBundleProduct("Liberator")

local limitedBundleProduct5 = MonetizationCatalog.GetLimitedBundleProduct("Umbra")

local limitedBundleProduct6 = MonetizationCatalog.GetLimitedBundleProduct("SinisterM200")

local list = {
	{
		BundleId = "XMAS26_SNOWDRIFT",
		Name = "Snowdrift Bundle",
		ProductId = MonetizationCatalog.GetLimitedBundleProduct("Snowdrift"),
		ImageId = 100508454771022,
		Price = 699,
		Currency = "Robux",
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
		Events = { "CHRISTMAS2026" },
		EndTimestamp = 1800741599,
		PrimaryItemId = "4054",
		Special = "PurpleGradient",
		Description = "Snowdrift Beamer, Frostcrown AK-47, Tainted Slasher Snow Globe charm (one per account) and 5,000 Z$.",
		Rewards = {
			ZBucks = 5000,
			CharmItemId = "C21",
			Items = {
				{ ItemId = "4054", Tradable = true },
				{ ItemId = "1365", Tradable = true },
			},
		},
	}, {
		BundleId = "XMAS26_SLEIGHMASTER",
		Name = "Sleighmaster Bundle",
		ProductId = MonetizationCatalog.GetLimitedBundleProduct("Sleighmaster"),
		ImageId = 96714718158645,
		Price = 499,
		Currency = "Robux",
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
		Events = { "CHRISTMAS2026" },
		EndTimestamp = 1800741599,
		PrimaryItemId = "1361",
		Description = "Sleighmaster, Frigid Nadir Peacemaker, Windcutter, Sleigh Bell charm (one per account) and 2,500 Z$.",
		Rewards = {
			ZBucks = 2500,
			CharmItemId = "C20",
			Items = {
				{ ItemId = "1361", Tradable = true },
				{ ItemId = "2164", Tradable = true },
				{ ItemId = "3123", Tradable = true },
			},
		},
	}, {
		BundleId = "SINISTER_M200_BUNDLE",
		ProductId = limitedBundleProduct6,
		Name = "Classic Pumpkin Premium Bundle",
		Description = [[
Includes:
- Classic Pumpkin Persuader [TRADEABLE]
- Classic Pumpkin Serbu Shotgun [TRADEABLE]
- Classic Pumpkin Mace [TRADEABLE]
- UMBRA Assault Halloween outfit [TRADEABLE]
- 5,000 Z$]],
		Currency = "Robux",
		ImageId = 106726414218982,

		BannerArt = {
			Aspect = 16 / 9,
			FocusTop = 0.08,
			MinVisibleHeight = 0.42,
		},
		Special = "PurpleGradient",
		EndTimestamp = 1795391999,
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
		Events = { "HALLOWEEN2026" },
		PrimaryItemId = "1352",
		Rewards = {
			ZBucks = 5000,

			Items = {
				{ ItemId = "1352", Tradable = true },
				{ ItemId = "2163", Tradable = true },
				{ ItemId = "3121", Tradable = true },
				{ ItemId = "4041", Tradable = true },
			},
		},
	}, {
		BundleId = "UMBRA_PREMIUM_BUNDLE",
		ProductId = limitedBundleProduct5,
		Name = "UMBRA Premium Bundle",
		Description = [[
Includes:
- UMBRA RSH-12 [TRADEABLE]
- UMBRA Pride Hatchet [TRADEABLE]
- 10,000 Z$]],
		Currency = "Robux",
		ImageId = 81042123085414,
		Special = "PurpleGradient",
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
		PrimaryItemId = "2160",
		Rewards = {
			ZBucks = 10000,
			Items = {
				{ ItemId = "2160", Tradable = true },
				{ ItemId = "3118", Tradable = true },
			},
		},
	}, {
		BundleId = "LIBERATOR_NIGHTHAVEN_AR45",
		ProductId = limitedBundleProduct4,
		Name = "Liberator Nighthaven AR-45 Premium Skin [LIMITED]",
		Description = [[
Includes:
- Liberator Nighthaven AR-45 [TRADEABLE]
- 2,000 Z$]],
		Currency = "Robux",
		ImageId = 137600960893968,
		Special = "PurpleGradient",
		EndTimestamp = 1785556800,
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
		PrimaryItemId = "1344",
		Rewards = {
			ZBucks = 2000,
			Items = {
				{
					ItemId = "1344",
					Tradable = true,
				},
			},
		},
	},
	{
		BundleId = "COLONIAL_WINCHESTER_1873",
		ProductId = limitedBundleProduct,
		Name = "Colonial Winchester 1873 Premium Skin [LIMITED]",
		Description = [[
Includes:
- Colonial Winchester 1873 [TRADEABLE]
- 2,000 Z$]],
		Currency = "Robux",
		ImageId = 131493567678988,
		Special = "PurpleGradient",
		EndTimestamp = 1765645200,
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
		Events = { "THANKSGIVING2025" },
		Hidden = true,
		PrimaryItemId = "1325",
		Rewards = {
			ZBucks = 2000,
			Items = {
				{
					ItemId = "1325",
					Tradable = true,
				},
			},
		},
	},
	{
		BundleId = "FRONTIER_MINUTEMAN",
		ProductId = limitedBundleProduct2,
		Name = "Frontier Minuteman Premium Outfit [LIMITED]",
		Description = [[
Includes:
- Frontier Minuteman Outfit [TRADEABLE]
- 3,000 Z$]],
		Currency = "Robux",
		ImageId = 138237913361324,
		Special = "PurpleGradient",
		EndTimestamp = 1765645200,
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
		Events = { "THANKSGIVING2025" },
		Hidden = true,
		PrimaryItemId = "4039",
		Rewards = {
			ZBucks = 3000,
			Items = {
				{
					ItemId = "4039",
					Tradable = true,
				},
			},
		},
	},
	{
		BundleId = "DESOLATE_GAZE_BUNDLE",
		ProductId = limitedBundleProduct3,
		Name = "Desolate Gaze Bundle",
		Description = [[
Includes:
- Desolate Gaze M200 Intervention [TRADEABLE]
- Desolate Gaze Serbu Super Shorty [TRADEABLE]
- Celyn [TRADEABLE]
- 3,000 Z$]],
		Currency = "Robux",
		Price = 699,
		ImageId = 80390619281513,
		Special = "PurpleGradient",
		EndTimestamp = 1769896800,
		IsDeveloperProduct = true,
		ProductType = "DeveloperProduct",
		Events = { "CHRISTMAS2025" },
		Hidden = true,
		PrimaryItemId = "1332",
		Rewards = {
			ZBucks = 3000,
			Items = {
				{
					ItemId = "1332",
					Tradable = true,
				},
				{
					ItemId = "2156",
					Tradable = true,
				},
				{
					ItemId = "3114",
					Tradable = true,
				},
			},
		},
	},
}

local function deepCopy(items)
	if typeof(items) ~= "table" then
		return items
	end

	local result = {}
	for k, item in pairs(items) do
		result[k] = deepCopy(item)
	end
	return result
end

local function isEventMatch(item, p): boolean -- 1 equivalent call inferred from this helper
	if not p or not item.Events then
		return true
	end

	for _, event in ipairs(item.Events) do
		if event == p then
			return true
		end
	end

	return false
end

function LimitedBundles.GetAll()
	local all = {}
	for _, item in ipairs(list) do
		if not item.Hidden and typeof(item.ProductId) == "number" then
			table.insert(all, deepCopy(item))
		end
	end
	return all
end

function LimitedBundles.GetShopEntries()
	local shopEntries = {}
	for _, item in ipairs(list) do
		if not item.Hidden and typeof(item.ProductId) == "number" then
			local shopEntry = deepCopy(item)
			shopEntry.Type = "Bundle"
			table.insert(shopEntries, shopEntry)
		end
	end
	return shopEntries
end

function LimitedBundles.GetEventEntries(p)
	local eventEntries = {}
	for _, item in ipairs(list) do
		if not item.Hidden and typeof(item.ProductId) == "number" and isEventMatch(item, p) then -- inferred equivalent call
			local eventEntry = deepCopy(item)
			eventEntry.Type = "LimitedBundle"
			table.insert(eventEntries, eventEntry)
		end
	end
	return eventEntries
end

function LimitedBundles.GetByProductId(productId)
	if typeof(productId) ~= "number" then
		return nil
	end
	for _, item in ipairs(list) do
		if item.ProductId == productId then
			return deepCopy(item)
		end
	end
	return nil
end

function LimitedBundles.GetByBundleId(bundleId)
	for _, item in ipairs(list) do
		if item.BundleId == bundleId then
			return deepCopy(item)
		end
	end
	return nil
end

return LimitedBundles