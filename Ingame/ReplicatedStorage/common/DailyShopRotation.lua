local ItemData = require(script.Parent.ItemData)

local DailyShopRotation = {}

DailyShopRotation.PERIOD_SECONDS = 86400
DailyShopRotation.EPOCH = 0
DailyShopRotation.SEED_SALT = 5918541
DailyShopRotation.SLOT_TEMPLATE = {
	"Rare",
	"Rare",
	"Unique",
	"Unique",
	"Typical",
	"Typical",
}
DailyShopRotation.MAX_SANE_PRICE = 100_000

local raritySet = {
	Rare = true,
	Unique = true,
	Typical = true,
}
local dict = {
	Rare = { "Rare", "Unique", "Typical" },
	Unique = { "Unique", "Typical", "Rare" },
	Typical = { "Typical", "Unique", "Rare" },
}

local function hashSeed(text) -- 1 equivalent call inferred from this helper
	local v = 0
	for i = 1, #text do
		v = (v * 31 + string.byte(text, i)) % 2147483647
	end
	return v
end

local function isEligible(rarity, data): boolean -- 1 equivalent call inferred from this helper
	local price = tonumber(data.Price)
	if data.Inactive or not price or price <= 0 or price >= DailyShopRotation.MAX_SANE_PRICE then
		return false
	end

	return raritySet[rarity] == true and data.Rarity == rarity and data.Featureable == true
end

local texts = {}
for k in pairs(dict) do
	local texts2 = {}
	for k2, item in pairs(ItemData.List) do
		if isEligible(k, item) then -- inferred equivalent call
			table.insert(texts2, tostring(k2))
		end
	end
	table.sort(texts2, function(a, b): boolean
		local number = tonumber(a)
		local number2 = tonumber(b)
		if number and number2 and number ~= number2 then
			return number < number2
		end
		return a < b
	end)
	texts[k] = texts2
end

local counts = {}
for _, key in ipairs(DailyShopRotation.SLOT_TEMPLATE) do
	counts[key] = (counts[key] or 0) + 1
end

local dict2 = {}
local function getShuffle(text, key)
	dict2[text] = dict2[text] or {}
	local entry = dict2[text][key]
	if entry then
		return entry
	end

	local clone = table.clone(texts[text])
	local seed = (DailyShopRotation.SEED_SALT + hashSeed(text) + key) % 2147483647 -- inferred equivalent call
	local random = Random.new(seed)
	for i = #clone, 2, -1 do
		local integer = random:NextInteger(1, i)
		clone[i], clone[integer] = clone[integer], clone[i]
	end
	dict2[text][key] = clone
	return clone
end

local function getBucketItem(text, p) -- 1 equivalent call inferred from this helper
	local len = #texts[text]
	if len == 0 then
		return nil
	end

	local rounded = math.floor(p / len)
	local remainder = p % len
	return getShuffle(text, rounded)[remainder + 1]
end

local function chooseSlotItem(key, p, count, slotItemSet)
	for _, v in ipairs(dict[key]) do
		local len = #texts[v]
		local count2 = counts[v] or 1
		if len > 0 and (v ~= key or len >= count) then
			local v2 = p * count2 + count - 1
			for i = 0, len - 1 do
				local bucketItem = getBucketItem(v, v2 + i) -- inferred equivalent call
				if bucketItem and not slotItemSet[bucketItem] then
					return bucketItem
				end
			end
		end
	end

	return nil
end

function DailyShopRotation.GetDayIndex(x): number
	return math.floor((x - DailyShopRotation.EPOCH) / DailyShopRotation.PERIOD_SECONDS)
end

function DailyShopRotation.GetPeriodBounds(p)
	local dayIndex = DailyShopRotation.GetDayIndex(p)
	local sum = DailyShopRotation.EPOCH + dayIndex * DailyShopRotation.PERIOD_SECONDS
	return sum, sum + DailyShopRotation.PERIOD_SECONDS
end

function DailyShopRotation.GetSelection(p: number)
	p = math.floor(p)
	local slotItems = {}
	local slotItemSet = {}
	local counts = {}

	for _, v in ipairs(DailyShopRotation.SLOT_TEMPLATE) do
		counts[v] = (counts[v] or 0) + 1
		local slotItem = chooseSlotItem(v, p, counts[v], slotItemSet)
		if slotItem then
			table.insert(slotItems, slotItem)
			slotItemSet[slotItem] = true
		end
	end

	return slotItems
end

function DailyShopRotation.IsFeaturedOn(p, fn): boolean
	fn = tostring(fn)
	for _, v in ipairs(DailyShopRotation.GetSelection(p)) do
		if v == fn then
			return true
		end
	end
	return false
end

return DailyShopRotation