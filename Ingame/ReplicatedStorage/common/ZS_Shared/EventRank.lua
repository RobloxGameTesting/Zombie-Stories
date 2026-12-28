local EventRank = {}

function EventRank.Tuning(p)
	return p.EventRank or p.PumpkinRank
end

function EventRank.MaxRank(p)
	return #EventRank.Tuning(p).Costs
end

function EventRank.DiscountPercent(value, p)
	local maxDiscount = 0
	for i, discount in pairs(EventRank.Tuning(value).Discounts) do
		if i <= (tonumber(p) or 0) and discount > maxDiscount then
			maxDiscount = discount
		end
	end
	return maxDiscount
end

function EventRank.ShopPrice(p, value, p2)
	if type(value) ~= "number" then
		return nil
	end
	local tuning = EventRank.Tuning(p)
	local remaining = 1 - EventRank.DiscountPercent(p, p2) / 100
	return math.floor(value * remaining / tuning.PriceRounding + 0.5) * tuning.PriceRounding
end

function EventRank.BoughtCount(dict, key): number
	if type(dict) ~= "table" then
		return 0
	end
	local entry = dict[tostring(key)]
	if entry == nil then
		entry = dict[key]
	end
	if entry == true then
		return 1
	end
	return if type(entry) == "number" and entry == entry and entry > 0 then math.floor(entry) else 0
end

function EventRank.OutfitFor(p, key)
	local tuning = EventRank.Tuning(p)
	local rankReward = (tuning.RankRewards or {})[key]
	return rankReward and rankReward.OutfitItemId or key == EventRank.MaxRank(p) and tuning.ExclusiveOutfitItemId or nil
end

function EventRank.ResolveReward(p, key, p2, callback)
	local tuning = EventRank.Tuning(p)
	local rankReward = (tuning.RankRewards or {})[key] or {}
	local state = {
		ZBucks = rankReward.ZBucks,
		CharmItemId = rankReward.CharmItemId,
		OutfitItemId = EventRank.OutfitFor(p, key),
		Crates = {},
		CrateConversions = {},
	}
	for _, crate in ipairs(rankReward.Crates or {}) do
		if tuning.RestrictedCrateZBucks == true and p2 ~= false then
			local result = callback(crate.CrateId)
			local price = result and result.Price
			local amount = crate.Amount

			if
				type(price) ~= "number"
				or price ~= price
				or price <= 0
				or price == math.huge
				or type(amount) ~= "number"
				or amount ~= amount
				or amount <= 0
				or amount == math.huge
				or amount % 1 ~= 0
				or price * amount == math.huge
			then
				return nil, "No valid Z-Bucks price for rank crate " .. tostring(crate.CrateId)
			end
			local zBucks = price * amount
			state.ZBucks = (state.ZBucks or 0) + zBucks
			table.insert(state.CrateConversions, { CrateId = crate.CrateId, Amount = amount, ZBucks = zBucks })
		else
			table.insert(state.Crates, table.clone(crate))
		end
	end
	return state
end

return EventRank