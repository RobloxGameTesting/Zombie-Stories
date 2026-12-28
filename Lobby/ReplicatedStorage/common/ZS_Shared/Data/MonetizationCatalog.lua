local MonetizationCatalog = {}
local RunService = game:GetService("RunService")

MonetizationCatalog.UniverseIds = {
	Live = 653118530,
	Testing = 1970013852,
}

local dict = {
	[MonetizationCatalog.UniverseIds.Live] = {
		Name = "Live",
		Passes = {
			Axiom = 1337735330,
			ArcadeFounders = 1338148424,
			DarkOps = 10505027,
			FadeSet = 923697735,
			GhilliePack = 12064516,
			LMaD = 1477676640,
			NightVision = 10504943,
			PinkPack = 12075296,
			RevivePlus = 10504574,
			Wasteland = 10767569,
		},
		LegacyPasses = {
			NightVision = { 6885070 },
			RevivePlus = { 6934680 },
		},
		Products = {
			CyberpunkCrate = 3711039941,
			CyberpunkCrate5 = 3711040090,
			HW26MinigunBuyer = 2368201611,
			Revive1 = 972288148,
			Revive3 = 1186217412,
			StarterPack = 1006869536,
			Unban = 1273018317,
			ZBucks1000 = 976830607,
			ZBucks3300 = 976830756,
			ZBucks9200 = 976830945,
			ZBucks24000 = 976831019,
			ZBucks58500 = 976831165,
		},

		GiftProducts = {
			Axiom = 3711505124,
			DarkOps = 3711505292,
			FadeSet = 3711505092,
			GhilliePack = 3711505194,
			NightVision = 3711505341,
			PinkPack = 3711505159,
			RevivePlus = 3711505381,
			Wasteland = 3711505249,
		},

		BundleProducts = {
			Axiom = 3724622490,
			DarkOps = 3724623168,
			FadeSet = 3724622903,
			GhilliePack = 3724623967,
			PinkPack = 3724623566,
			Wasteland = 3724623385,
		},
		LimitedBundleProducts = {
			Snowdrift = 3751675882,
			Sleighmaster = 3751675900,
			ColonialWinchester = 3462043569,
			DesolateGaze = 3491113031,
			FrontierMinuteman = 3462423506,
			Liberator = 3610114698,
			SinisterM200 = 3723158563,
			Umbra = 3711459053,
		},
	},
	[MonetizationCatalog.UniverseIds.Testing] = {
		Name = "Testing",
		Passes = {
			Axiom = 1966213229,
			DarkOps = 1966195241,
			FadeSet = 927035837,
			GhilliePack = 1965799254,
			NightVision = 1963285585,
			PinkPack = 1961821585,
			RevivePlus = 1965967284,
			Wasteland = 1962289539,
		},
		LegacyPasses = {},
		Products = {
			CyberpunkCrate = 3711039893,
			CyberpunkCrate5 = 3711040146,
			HW26MinigunBuyer = 2320543108,
			Revive1 = 3710670561,
			Revive3 = 3710670454,
			StarterPack = 3710670469,
			ZBucks1000 = 3710670538,
			ZBucks3300 = 3710670526,
			ZBucks9200 = 3710670515,
			ZBucks24000 = 3710670503,
			ZBucks58500 = 3710670491,
		},

		GiftProducts = {
			Axiom = 3710670818,
			DarkOps = 3710670909,
			FadeSet = 3710670793,
			GhilliePack = 3710670873,
			NightVision = 3710670921,
			PinkPack = 3710670849,
			RevivePlus = 3710670932,
			Wasteland = 3710670890,
		},
		BundleProducts = {
			Axiom = 3724624341,
			DarkOps = 3724624912,
			FadeSet = 3724624586,
			GhilliePack = 3724625506,
			PinkPack = 3724625262,
			Wasteland = 3724625115,
		},
		LimitedBundleProducts = {
			Snowdrift = 3751675826,
			Sleighmaster = 3751675859,
			SinisterM200 = 3723158563,
			Umbra = 3711363599,
		},
	},
}

local entry = dict[game.GameId]

local function get(a, b) -- 4 equivalent calls inferred from this helper
	local v = entry and entry[a]
	local v2 = v and v[b] or nil

	return if v2 ~= 0 then v2 else nil
end

local function getWithStudioFallback(a, b) -- 3 equivalent calls inferred from this helper
	local result = get(a, b) -- inferred equivalent call
	if result or entry or not RunService:IsStudio() then
		return result
	end
	local entry2 = dict[MonetizationCatalog.UniverseIds.Testing][a][b]
	return if entry2 ~= 0 then entry2 else nil
end

function MonetizationCatalog.GetEnvironmentName()
	return entry and entry.Name or "Unsupported"
end

function MonetizationCatalog.IsSupportedUniverse(): boolean
	return entry ~= nil
end

function MonetizationCatalog.GetPass(key: string)
	return get("Passes", key) -- inferred equivalent call
end

function MonetizationCatalog.GetPassIds(key: string)
	local passIds = {}
	local pass = MonetizationCatalog.GetPass(key)
	if pass then
		table.insert(passIds, pass)
	end
	for _, passId in ipairs(get("LegacyPasses", key) or {}) do -- inferred equivalent call
		table.insert(passIds, passId)
	end
	return passIds
end

function MonetizationCatalog.GetProduct(key: string)
	return get("Products", key) -- inferred equivalent call
end

function MonetizationCatalog.GetStudioTestProduct(key: string)
	if not RunService:IsStudio() then
		return nil
	end
	local entry = dict[MonetizationCatalog.UniverseIds.Testing]
	return entry and entry.Products[key] or nil
end

function MonetizationCatalog.GetPassForPreview(key: string)
	local pass = MonetizationCatalog.GetPass(key)
	if pass or not RunService:IsStudio() then
		return pass
	end
	local entry = dict[MonetizationCatalog.UniverseIds.Testing]
	return entry and entry.Passes[key] or nil
end

function MonetizationCatalog.GetProductForPreview(p: string)
	return MonetizationCatalog.GetProduct(p) or MonetizationCatalog.GetStudioTestProduct(p)
end

function MonetizationCatalog.GetProductForStudioReceipt(p: string)
	local product = MonetizationCatalog.GetProduct(p)
	if product then
		return product
	end
	return MonetizationCatalog.GetStudioTestProduct(p)
end

function MonetizationCatalog.GetGiftProduct(p: string)
	return getWithStudioFallback("GiftProducts", p) -- inferred equivalent call
end

function MonetizationCatalog.GetBundleProduct(p: string)
	return getWithStudioFallback("BundleProducts", p) -- inferred equivalent call
end

function MonetizationCatalog.GetLimitedBundleProduct(p: string)
	return getWithStudioFallback("LimitedBundleProducts", p) -- inferred equivalent call
end

return MonetizationCatalog