local GiftProducts = {}
local MonetizationCatalog = require(script.Parent.MonetizationCatalog)
local GiftCatalog = require(script.Parent.GiftCatalog)

local set = {}
local permanentGiftDefinitions = {}
local dict = {}
local displayNames = {}
local bundleProductSet = {}

local function registerRepeatable(key, displayName) -- 1 equivalent call inferred from this helper
	local product = MonetizationCatalog.GetProduct(key)
	if product then
		set[product] = true
		displayNames[product] = displayName
	end
end

local function registerPermanent(entry)
	local v = {
		PassKey = entry.PassKey,
		PassId = MonetizationCatalog.GetPass(entry.PassKey),
		EntitlementKey = entry.EntitlementKey,
		Repeatable = entry.Repeatable == true,
	}

	dict[entry.PassKey] = v

	local bundleProduct = MonetizationCatalog.GetBundleProduct(entry.PassKey)
	if bundleProduct then
		bundleProductSet[bundleProduct] = true
	end
	for _, key in { MonetizationCatalog.GetGiftProduct(entry.PassKey) or false, bundleProduct or false } do
		if key then
			set[key] = true
			permanentGiftDefinitions[key] = v
			displayNames[key] = entry.DisplayName
		end
	end
end

for _, entry in ipairs(GiftCatalog.Entries) do
	if entry.Kind == "ZBucks" or entry.Kind == "Revive" or entry.Kind == "Crate" then
		registerRepeatable(entry.Key, entry.DisplayName) -- inferred equivalent call
	elseif entry.Kind == "Permanent" then
		registerPermanent(entry)
	elseif entry.Kind == "LimitedBundle" then
		local limitedBundleProduct = MonetizationCatalog.GetLimitedBundleProduct(entry.ProductKey)
		if limitedBundleProduct then
			set[limitedBundleProduct] = true
			displayNames[limitedBundleProduct] = entry.DisplayName
		end
	end
end

function GiftProducts.IsGiftableProduct(value): boolean
	return typeof(value) == "number" and set[value] == true
end

function GiftProducts.ResolvePromptProduct(value: number?, value2: number?): number?
	if GiftProducts.IsGiftableProduct(value2) then
		return value2
	end
	if GiftProducts.IsGiftableProduct(value) then
		return value
	end
	return nil
end

function GiftProducts.GetPermanentGiftDefinition(key: number)
	return permanentGiftDefinitions[key]
end

function GiftProducts.GetPermanentGiftDefinitionByPassKey(key: string)
	return dict[key]
end

function GiftProducts.GetPermanentGiftDefinitions()
	return permanentGiftDefinitions
end

function GiftProducts.GetDisplayName(key: number)
	return displayNames[key]
end

function GiftProducts.IsBundlePurchaseProduct(key): boolean
	return bundleProductSet[key] == true
end

return GiftProducts