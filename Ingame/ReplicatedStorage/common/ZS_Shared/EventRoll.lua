local EventRoll = { Cost = 100, Total = 1_000_000 }

EventRoll.AnnounceDelay = 13

local list = {
	{ "Jackpot", 100, { "4051" } },
	{ "Ultra", 1500, { "4053" } },
	{ "Ultra", 2000, { "3124", "3125" } },
	{ "Epic", 5000, { "1353", "1354", "1355", "1356" } },
	{ "Rare", 10000, { "1357", "1358", "2165" } },
	{ "Charm", 10000, { "C17" } },
	{ "Uncommon", 12500, { "1121", "1074" } },
	{ "Charm", 25000, { "C13", "C14", "C15", "C16" } },
	{ "Uncommon", 30000, { "1362" } },
	{ "Common", 50000, { "2170", "1335" } },
}

EventRoll.Guarantee = 30
local tierSet = { Jackpot = true, Ultra = true, Epic = true, Rare = true }

function EventRoll.RollsLeft(value: number?): number
	return math.max(1, EventRoll.Guarantee - (value or 0))
end

function EventRoll.NextDry(value: number?, p)
	return if tierSet[p.Tier] then 0 else (value or 0) + 1
end

function EventRoll.EffectivePoints(value: number?, p): number
	return if p == false then math.max(0, value or 0) else 0
end

function EventRoll.Luck(x)
	return 1.5 * x / (x + 14)
end

local function guarantee(items)
	local sum = 0
	local total = EventRoll.Total
	local foundItem
	for _, item in items do
		sum += if tierSet[item.Tier] then item.Weight else 0
	end
	for _, item in items do
		item.Weight = if tierSet[item.Tier] then item.Weight * EventRoll.Total // sum else 0
		total -= item.Weight
		if item.Weight > 0 then foundItem = item end
	end

	foundItem.Weight += total
	return items
end

function EventRoll.Odds(p, callback, value)
	local sum = 0
	local list2 = {}
	local sum2 = 0
	local luck = EventRoll.Luck(p)
	for _, list3 in list do
		local tier, v, v2 = table.unpack(list3)
		local v3 = if tier == "Charm" then 0 else math.round(v * luck)
		for _, v4 in v2 do
			if tier == "Charm" and callback and callback(v4) then
				sum += v / 2
			else
				local state = { Tier = tier, Weight = v + v3 }
				if tier == "Charm" then
					state.CharmItemId = v4
				else
					state.ItemId = v4
				end
				table.insert(list2, state)
				sum2 += v3
			end
		end
	end

	for _, v in {
		{ 25, 329_000 - sum2 + sum },
		{ 50, 205_000 },
		{ 100, 100_000 },
		{ 500, sum + 30400 },
		{ 1000, 15000 },
	} do
		table.insert(list2, { Tier = "ZBucks", Weight = v[2], ZBucks = v[1] })
	end
	return if EventRoll.RollsLeft(value) == 1 then guarantee(list2) else list2
end

function EventRoll.Draw(items, p: number)
	for _, item in items do
		p -= item.Weight
		if p <= 0 then
			return item
		end
	end
	error("Invalid Saint Nick draw")
end

local rarities = { "Typical", "Typical", "Unique" }
local points = { Typical = 1, Unique = 2 }
local byRarity = { Typical = 2, Unique = 1 }
function EventRoll.Naughty(p, p2)
	local remainder = p % #rarities
	local rarity = rarities[remainder + 1]
	local sum = p // #rarities * byRarity[rarity] + (if rarity == "Typical" then remainder else 0)
	local list = {}
	local set = {}
	for _, v in { "Primary", "Secondary", "Melee" } do
		for _, v2 in p2.BuildPool(v, rarity) do
			if not set[v2] then
				set[v2] = true
				table.insert(list, v2)
			end
		end
	end
	assert(#list > 0, "No crate skins for " .. rarity)
	table.sort(list)
	local v = (sum // #list * 7919 + (rarity == "Typical" and 2601 or 5202)) % 2147483646 + 1
	local itemId
	for _ = 0, sum % #list do
		v = v * 48271 % 2147483647
		itemId = table.remove(list, 1 + v % #list)
	end
	return { ItemId = itemId, Rarity = rarity, Points = points[rarity] }
end

function EventRoll.IsEquipped(p, p2): boolean
	for _, class in p.Classes do
		for _, v in class do
			if v == p2 then
				return true
			end
		end
	end
	return false
end

return EventRoll