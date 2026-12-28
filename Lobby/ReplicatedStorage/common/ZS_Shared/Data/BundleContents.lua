local LimitedBundles = require(script.Parent.LimitedBundles)
local MonetizationCatalog = require(script.Parent.MonetizationCatalog)

local BundleContents = {}

local byBundleKey = {
	DarkOps = {
		Kind = "GamePass",
		GrantKey = "DarkOps",
		Rewards = {
			ZBucks = 1500,
			Items = {
				{ ItemId = "4014", Tradable = true },
				{ ItemId = "4015", Tradable = true },
				{ ItemId = "4016", Tradable = true },
				{ ItemId = "1112", Tradable = true },
				{ ItemId = "2043", Tradable = true },
				{ ItemId = "3022", Tradable = true },
			},
		},
	},
	Wasteland = {
		Kind = "GamePass",
		GrantKey = "Wasteland",
		Rewards = {
			ZBucks = 2000,
			Items = {
				{ ItemId = "1115", Tradable = true },
				{ ItemId = "1116", Tradable = true },
				{ ItemId = "4017", Tradable = true },
			},
		},
	},
	PinkPack = {
		Kind = "GamePass",
		GrantKey = "PinkPack",
		Rewards = {
			ZBucks = 1500,
			Items = {
				{ ItemId = "1129", Tradable = true },
				{ ItemId = "1128", Tradable = true },
				{ ItemId = "1127", Tradable = true },
				{ ItemId = "4019", Tradable = true },
				{ ItemId = "4020", Tradable = true },
				{ ItemId = "4021", Tradable = true },
				{ ItemId = "4018", Tradable = true },
				{ ItemId = "2053", Tradable = true },
				{ ItemId = "3032", Tradable = true },
			},
		},
	},
	GhilliePack = {
		Kind = "GamePass",
		GrantKey = "GhilliePack",
		Rewards = {
			ZBucks = 2000,
			Items = {
				{ ItemId = "1131", Tradable = true },
				{ ItemId = "4023", Tradable = true },
			},
		},
	},
	FadeSet = {
		Kind = "GamePass",
		GrantKey = "FadeSet",
		Rewards = {
			ZBucks = 2000,
			Items = {
				{ ItemId = "1235", Tradable = true },
				{ ItemId = "1236", Tradable = true },
				{ ItemId = "2096", Tradable = true },
				{ ItemId = "3080", Tradable = true },
				{ ItemId = "3081", Tradable = true },
			},
		},
	},
	Axiom = {
		Kind = "GamePass",
		GrantKey = "Axiom",
		Rewards = {
			ZBucks = 2000,
			Items = {
				{ ItemId = "2129", Tradable = true },
				{ ItemId = "3099", Tradable = true },
				{ ItemId = "1295", Tradable = true },
			},
		},
	},
	ArcadeFounders = {
		Kind = "GamePass",
		GrantKey = "ArcadeFounders",
		Rewards = {
			ZBucks = 2000,
			Items = {
				{ ItemId = "4037" },
				{ ItemId = "1294" },
				{ ItemId = "2128" },
				{ ItemId = "3098" },
			},
		},
	},
	LMaD = {
		Kind = "GamePass",
		GrantKey = "LMaD",
		Rewards = {
			ZBucks = 5000,
			Items = {
				{ ItemId = "1307", Tradable = true },
				{ ItemId = "2140", Tradable = true },
				{ ItemId = "3102", Tradable = true },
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

function BundleContents.GetByKey(bundleKey: string)
	local items = byBundleKey[bundleKey]
	if not items then
		local result = LimitedBundles.GetByBundleId(bundleKey)
		if result then
			result.Kind = "DeveloperProduct"
			result.GiftProductId = result.ProductId
		end
		return result
	end

	local copy = deepCopy(items)
	copy.BundleKey = bundleKey
	copy.ProductId = MonetizationCatalog.GetPass(bundleKey)
	copy.BundleProductId = MonetizationCatalog.GetBundleProduct(bundleKey)
	copy.GiftProductId = MonetizationCatalog.GetGiftProduct(bundleKey)
	return copy
end

function BundleContents.Get(giftProductId: number?)
	if giftProductId then
		for k in pairs(byBundleKey) do
			if
				MonetizationCatalog.GetPass(k) == giftProductId
				or MonetizationCatalog.GetBundleProduct(k) == giftProductId
			then
				return BundleContents.GetByKey(k)
			end
		end
	end

	local result = LimitedBundles.GetByProductId(giftProductId)
	if result then
		result.Kind = "DeveloperProduct"
		result.GiftProductId = giftProductId
		return result
	end

	return nil
end

function BundleContents.GetAll()
	local all = {}
	for k in pairs(byBundleKey) do
		local result = BundleContents.GetByKey(k)
		if result.ProductId then
			all[result.ProductId] = result
		end
	end
	return all
end

return BundleContents