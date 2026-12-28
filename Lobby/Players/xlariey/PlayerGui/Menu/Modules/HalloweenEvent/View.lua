local View = {}

function View.FormatInteger(value): string
	local rounded = math.floor(tonumber(value) or 0)
	local text = tostring(math.abs(rounded))
	local text2 = text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return (rounded < 0 and "-" or "") .. text2
end

function View.FormatDuration(seconds): string
	local seconds2 = math.max(0, math.floor(tonumber(seconds) or 0))
	local days = math.floor(seconds2 / 86400)
	local seconds3 = seconds2 % 86400
	local text = string.format(
		"%02d:%02d:%02d",
		math.floor(seconds3 / 3600),
		math.floor(seconds3 % 3600 / 60),
		seconds3 % 60
	)
	return if days > 0 then string.format("%dD %s", days, text) else text
end

local function round10(x): number -- 2 equivalent calls inferred from this helper
	return math.floor(x / 10 + 0.5) * 10
end

local function count(p): number -- 12 equivalent calls inferred from this helper
	local number = tonumber(p)
	return if number and number == number and number > 0 then math.floor(number) else 0
end

function View.Row(data, object)
	local eventCurrency = type(data) == "table" and data.EventCurrency
	local v = type(eventCurrency) == "table" and eventCurrency[object.DataStoreKey]
	return if type(v) == "table" then v else {}
end

function View.Balance(p)
	return count(p and p.Balance) -- inferred equivalent call
end

function View.Rank(p, p2): number
	return math.clamp(count(p and p.PumpkinRank), 0, #p2.PumpkinRank.Costs) -- inferred equivalent call
end

function View.DiscountPercent(object, p)
	return object:GetDiscountPercent(p)
end

function View.RankRewards(p, key)
	local pumpkinRank = p.PumpkinRank
	local rankReward = pumpkinRank.RankRewards[key] or {}
	local result = {}
	if key == #pumpkinRank.Costs then
		table.insert(result, { Kind = "Outfit", ItemId = pumpkinRank.ExclusiveOutfitItemId })
	end
	local percent = pumpkinRank.Discounts[key]
	if percent then
		table.insert(result, { Kind = "Discount", Percent = percent, Text = percent .. "%" })
	end
	if rankReward.CharmItemId then
		table.insert(result, { Kind = "Charm", CharmItemId = rankReward.CharmItemId })
	end
	for _, crate in ipairs(rankReward.Crates or {}) do
		table.insert(result, {
			Kind = "Crate",
			CrateId = crate.CrateId,
			Amount = crate.Amount,
			Text = "x" .. crate.Amount,
		})
	end

	if rankReward.ZBucks then
		table.insert(result, {
			Kind = "ZBucks",
			Amount = rankReward.ZBucks,
			Text = View.FormatInteger(rankReward.ZBucks),
		})
	end
	return result
end

local function crateCount(items) -- 2 equivalent calls inferred from this helper
	local sum = 0
	for _, item in items do
		if item.Kind == "Crate" then
			sum += item.Amount
		end
	end
	return sum
end

View.RankBarHint = "Deposit your candy here to level up!"

function View.DailyCap(p, p2, p3)
	local rounded = math.floor(p3 / p.SecondsPerDay)
	local count2
	if type(p2) == "table" and count(p2.DropDay) == rounded then -- inferred equivalent call
		count2 = count(p2.DropToday) -- inferred equivalent call
	else
		count2 = 0
	end
	local dailyCap = p.Drops.DailyCap
	return { Count = count2, Cap = dailyCap, ResetIn = View.DailyResetIn(p, p3), Locked = dailyCap <= count2 }
end

function View.ResetCountdown(resetIn): string
	local seconds = math.max(0, math.floor(tonumber(resetIn) or 0))
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor(seconds % 3600 / 60)
	if hours > 0 then
		return string.format("%dh %02dm", hours, minutes)
	end
	return string.format("%dm %02ds", minutes, seconds % 60)
end

function View.DailyCapText(data): string
	return string.format(
		"%s / %s candy today · resets in %s",
		View.FormatInteger(data.Count),
		View.FormatInteger(data.Cap),
		View.ResetCountdown(data.ResetIn)
	)
end

function View.OfferInfo(p, p2)
	return {
		Name = p2 and p2.Name or "Halloween Item " .. p.Slot,
		Rarity = p2 and p2.Rarity or "Stock",
	}
end

function View.Offer(object, data, p, p2, p3)
	local rank
	if p3 then
		rank = math.clamp(count(p and p.PumpkinRank), 0, p3.MaxRank(object)) -- inferred equivalent call
	else
		rank = View.Rank(p, object)
	end
	local isZBucks = data.Currency == "ZBucks"
	local balance = if isZBucks then count(p2) else View.Balance(p) -- inferred equivalent call

	local price
	if isZBucks then
		price = data.Price
	elseif p3 then
		price = p3.ShopPrice(object, data.Price, rank)
	else
		price = object:GetShopPrice(data.Price, rank)
	end
	return {
		Slot = data.Slot,
		ZBucks = isZBucks,
		BasePrice = data.Price,
		Price = price,
		Discounted = price ~= data.Price,
		Rank = rank,
		Balance = balance,
		Affordable = balance >= price,
		Need = math.max(0, price - balance),
	}
end

function View.PriceText(p)
	return if p.ZBucks then View.FormatInteger(p.Price) .. " Z$" else View.FormatInteger(p.Price)
end

function View.NeedMoreText(p)
	return "YOU NEED " .. View.FormatInteger(p) .. " MORE"
end

local replacement = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }

function View.EscapeRichText(p)
	return (string.gsub(tostring(p), "[&<>\"']", replacement))
end

function View.ConfirmPriceText(data, value)
	local text = View.FormatInteger(data.Price) .. (data.ZBucks and " Z-Bucks" or " " .. (value or "Candy"))
	if data.Discounted and not data.ZBucks then
		return string.format('<font transparency="0.4"><s>%s</s></font> %s', View.FormatInteger(data.BasePrice), text)
	end
	return text
end

function View.ConfirmText(p, data, value): string
	return string.format('Purchase "%s"?\n%s', View.EscapeRichText(p), View.ConfirmPriceText(data, value))
end

function View.ZBucksText(p, flag)
	local count2 = count(p) -- inferred equivalent call
	if not flag or count2 < 10000 then
		return View.FormatInteger(count2)
	end
	for _, v in { { 1_000_000_000, "B" }, { 1_000_000, "M" }, { 1000, "K" } } do
		if count2 >= v[1] then
			local rounded = math.floor(count2 * 10 / v[1])
			local text
			if rounded >= 1000 or rounded % 10 == 0 then
				text = tostring(math.floor(rounded / 10))
			else
				text = string.format("%d.%d", rounded // 10, rounded % 10)
			end
			return text .. v[2]
		end
	end
	return View.FormatInteger(count2)
end

function View.HeaderFit(p, p2, p3, p4, p5: number)
	local sum = p3 + p2 + p4
	if p5 > 0 and p >= sum + p2 + p5 then
		return { Perk = true, ShortZ = false }
	end
	return { Perk = false, ShortZ = sum > p }
end

function View.PerkChip(object, p): string?
	local discountPercent = View.DiscountPercent(object, p)
	return if discountPercent > 0 then string.format("RANK %d: %d%% OFF", p, discountPercent) else nil
end

local function charmsUpTo(object, count2) -- 1 equivalent call inferred from this helper
	local count3 = 0
	for i = 1, count2 do
		local rankReward = object.PumpkinRank.RankRewards[i]
		if rankReward and rankReward.CharmItemId then
			count3 += 1
		end
	end
	return count3
end

function View.PerkText(object, count2)
	local len = #object.PumpkinRank.Costs
	local discountPercent = View.DiscountPercent(object, count2)
	local count3 = charmsUpTo(object, count2) -- inferred equivalent call
	if discountPercent <= 0 and count3 <= 0 then
		return "NO PERK YET"
	elseif count3 <= 0 then
		return string.format("%d%% OFF THE EVENT SHOP", discountPercent)
	end
	local text = string.format("%d%% OFF", discountPercent)
	if count3 > 0 then
		text ..= string.format(" + %d CHARM%s", count3, count3 == 1 and "" or "S")
	end
	return if count2 >= len then text .. " + OUTFIT" else text
end

function View.OutfitTitle(p): string
	return "THE " .. string.upper(p.PumpkinRank.ExclusiveOutfitName)
end

function View.RankRewardText(p, p2)
	local result = View.RankRewards(p, p2)
	if #result == 1 and result[1].Kind == "Discount" then
		return string.format("%d%% OFF THE EVENT SHOP", result[1].Percent)
	end
	local list = {}
	local result2 = crateCount(result) -- inferred equivalent call
	for _, rankReward in result do
		if rankReward.Kind == "Discount" then
			table.insert(list, rankReward.Percent .. "% OFF")
		elseif rankReward.Kind == "Charm" then
			table.insert(list, "A CHARM")
		elseif rankReward.Kind == "Crate" and result2 > 0 then
			table.insert(list, string.format("%d CRATE%s", result2, result2 == 1 and "" or "S"))
			result2 = 0
		elseif rankReward.Kind == "ZBucks" then
			table.insert(list, "Z-BUCKS")
		end
	end
	local text = table.concat(list, " + ")
	return if p2 == #p.PumpkinRank.Costs then View.OutfitTitle(p) .. ", " .. text else text
end

function View.NextPill(p, p2: number)
	if p2 >= #p.PumpkinRank.Costs then
		return { Tag = "MAXED", Text = "ALL REWARDS UNLOCKED", Maxed = true }
	end
	return {
		Tag = "NEXT",
		Text = string.format("RANK %d: %s", p2 + 1, View.RankRewardText(p, p2 + 1)),
		Maxed = false,
	}
end

function View.RankTile(p, p2, rank)
	local rank2 = View.Rank(p2, p)
	local len = #p.PumpkinRank.Costs
	local rankReward = p.PumpkinRank.RankRewards[rank]
	local rewards = {}
	for _, reward in View.RankRewards(p, rank) do
		if reward.Kind ~= "Outfit" then
			table.insert(rewards, reward)
		end
	end
	return {
		Rank = rank,
		Status = rank2 >= rank and "Reached" or rank == rank2 + 1 and "Next" or "Locked",

		Discount = p.PumpkinRank.Discounts[rank],
		Rewards = rewards,
		Charm = rankReward ~= nil and rankReward.CharmItemId ~= nil,
		CharmItemId = rankReward and rankReward.CharmItemId,
		ZBucks = if rankReward and rankReward.ZBucks then View.FormatInteger(rankReward.ZBucks) else nil,
		Capstone = rank == len,
	}
end

function View.Contributed(p, p2): number
	local rank = View.Rank(p, p2)
	local cost = p2.PumpkinRank.Costs[rank + 1]
	return if cost then math.min(count(p and p.RankContributed), cost) else 0 -- inferred equivalent call
end

function View.Contribution(p, p2)
	local rank = View.Rank(p2, p)
	local cost = p.PumpkinRank.Costs[rank + 1]
	if not cost then
		return { Max = true, Rank = rank, Label = "MAX RANK", Text = "ECLIPSE RANK MAXED: ALL REWARDS UNLOCKED" }
	end
	local contributed = View.Contributed(p2, p)
	local remaining = cost - contributed
	local balance = View.Balance(p2)
	local disabled = balance <= 0
	local buttons = {}
	local amountSet = {}
	for _, v in { round10(cost * 0.25), round10(cost * 0.5), remaining } do -- inferred equivalent call
		local amount = math.min(v, remaining)
		if not disabled then
			amount = math.min(amount, balance)
		end
		if amount > 0 and not amountSet[amount] then
			amountSet[amount] = true
			table.insert(buttons, {
				Amount = amount,
				Text = "+" .. View.FormatInteger(amount),
				Completes = not disabled and amount == remaining,
				Disabled = disabled,
			})
		end
	end
	return {
		Max = false,
		Rank = rank,
		Cost = cost,
		Contributed = contributed,
		Remaining = remaining,
		Label = "TOWARD RANK " .. rank + 1,
		Text = View.FormatInteger(contributed) .. " / " .. View.FormatInteger(cost),
		Buttons = buttons,
	}
end

function View.BarDisplay(p, p2: number, p3)
	local cost = p.PumpkinRank.Costs[p2 + 1]
	if not cost then
		return { Fraction = 1, Text = "ECLIPSE RANK MAXED: ALL REWARDS UNLOCKED", Max = true }
	end
	local clamped = math.clamp(math.floor((tonumber(p3) or 0) + 0.5), 0, cost)
	return {
		Fraction = math.clamp((tonumber(p3) or 0) / cost, 0, 1),
		Text = View.FormatInteger(clamped) .. " / " .. View.FormatInteger(cost),
		Max = false,
	}
end

function View.BarSteps(p, p2, p3)
	if not p2 or not p3 then
		return nil
	end
	local costs = p.PumpkinRank.Costs
	if p3.Rank == p2.Rank then
		if costs[p3.Rank + 1] and p3.Contributed > p2.Contributed then
			return { { Rank = p2.Rank, From = p2.Contributed, To = p3.Contributed } }
		end
		return nil
	elseif p3.Rank ~= p2.Rank + 1 or not costs[p3.Rank] then
		return nil
	end
	local list = { { Rank = p2.Rank, From = p2.Contributed, To = costs[p3.Rank], RankUp = true } }
	if costs[p3.Rank + 1] and p3.Contributed > 0 then
		table.insert(list, { Rank = p3.Rank, From = 0, To = p3.Contributed })
	end
	return list
end

function View.CapstoneAnimated(p, p2): boolean
	return View.Rank(p2, p) < #p.PumpkinRank.Costs
end

function View.RankReachedToast(text, level): string
	local result = View.RankRewards(text, level)
	local result2 = crateCount(result) -- inferred equivalent call
	local list = {}
	for _, rankReward in result do
		if rankReward.Kind == "Outfit" then
			table.insert(list, "OUTFIT")
		elseif rankReward.Kind == "Discount" then
			table.insert(list, rankReward.Percent .. "% OFF")
		elseif rankReward.Kind == "Charm" then
			table.insert(list, "CHARM")
		elseif rankReward.Kind == "Crate" and result2 > 0 then
			table.insert(list, result2 == 1 and "CRATE" or "CRATES")
			result2 = 0
		elseif rankReward.Kind == "ZBucks" then
			table.insert(list, "Z-BUCKS")
		end
	end
	return string.format("ECLIPSE RANK %d REACHED: %s", level, table.concat(list, " + "))
end

function View.ShopEnd(p): number
	return math.max(p.ShopEndTimestamp or p.EndTimestamp, p.EndTimestamp)
end

function View.Phase(p, p2): string
	if View.ShopEnd(p) < p2 then
		return "Closed"
	elseif p.EndTimestamp < p2 then
		return "Grace"
	end
	return "Earning"
end

local function deadline(p, p2) -- 2 equivalent calls inferred from this helper
	return if View.Phase(p, p2) == "Grace" then View.ShopEnd(p) else p.EndTimestamp
end

function View.IsUrgent(p, p2): boolean
	local phase = View.Phase(p, p2)
	return phase ~= "Closed" and deadline(p, p2) - p2 <= 86400 -- inferred equivalent call
end

function View.CardTimer(ms, p)
	local phase = View.Phase(ms, p)
	if phase == "Closed" then
		return ""
	end
	local text = phase == "Grace" and "SHOP CLOSES IN " or "ENDS IN "
	return text .. View.FormatDuration(deadline(ms, p) - p) -- inferred equivalent call
end

function View.HeaderTimer(a, b)
	local phase = View.Phase(a, b)
	if phase == "Closed" then
		return "EVENT CLOSED"
	end
	return View.CardTimer(a, b)
end

function View.EventTimer(a, b)
	return { Text = View.HeaderTimer(a, b) }
end

function View.DailyResetIn(p, p2: number)
	local secondsPerDay = p.SecondsPerDay
	return secondsPerDay - math.floor(p2) % secondsPerDay
end

local function goalTitle(data) -- 1 equivalent call inferred from this helper
	return data.GoalText or string.upper(data.Title or "")
end

function View.CrateText(rewardCrates): string?
	local sum = 0
	for _, option in ipairs(rewardCrates or {}) do
		sum += option.Amount
	end
	if sum == 0 then
		return nil
	end
	return string.format("+%d %s", sum, sum == 1 and "CRATE" or "CRATES")
end

function View.Reward(data)
	if data.RewardType == "Item" then
		return { Kind = "Item", ItemId = data.RewardItemId }
	elseif data.RewardType == "ZBucks" then
		return {
			Kind = "ZBucks",
			Text = View.FormatInteger(data.RewardAmount or 0),
			CrateText = View.CrateText(data.RewardCrates),
		}
	end
	return { Kind = "Candy", Text = "+" .. View.FormatInteger(data.RewardAmount or 0) }
end

function View.ClaimButton(current, requiredCount, claimed)
	if claimed then
		return { Text = "CLAIMED", State = "Claimed" }
	elseif current >= requiredCount then
		return { Text = "CLAIM", State = "Claim" }
	end
	return { Text = current > 0 and "IN PROGRESS" or "NOT STARTED", State = "Progress" }
end

local dict = { NoMercy = "No Mercy", AnyStory = "All stories" }
function View.ScopePill(p, data)
	local goalScopes = type(p) == "table" and p.GoalScopes
	return dict[type(goalScopes) == "table" and goalScopes[data.Event] or ""]
end

local function goalRow(object, kind, id, props, data)
	local requiredCount = math.max(1, props.RequiredCount or 1)
	local claimed = data.claimed == true or data.rewarded == true
	local current = if claimed then requiredCount else math.min(requiredCount, count(data.count)) -- inferred equivalent call
	return {
		Kind = kind,
		Id = id,
		Title = goalTitle(props), -- inferred equivalent call
		Scope = View.ScopePill(object, props),
		Placeholder = props.Placeholder == true,
		Current = current,
		Goal = requiredCount,
		Reward = View.Reward(props),
		Claimed = claimed,
		Button = View.ClaimButton(current, requiredCount, claimed),
	}
end

View.GoalRow = goalRow

function View.TrailRows(object, data)
	local stats = type(data) == "table" and data.Stats
	local uniqueAward = stats and stats.UniqueAwards and stats.UniqueAwards[object.DataStoreKey] or {}
	local result = {}
	for _, reward in ipairs(object.Rewards) do
		if reward.TrailStep then
			table.insert(result, goalRow(object, "Trail", reward.RewardId, reward, uniqueAward[reward.RewardId] or {}))
		end
	end
	return result
end

function View.DailyRows(object, data, p)
	local dailyGoals = View.Row(data, object).DailyGoals
	local rounded = math.floor(p / object.SecondsPerDay)
	local progress
	if type(dailyGoals) == "table" and count(dailyGoals.Day) == rounded and type(dailyGoals.Progress) == "table" then -- inferred equivalent call
		progress = dailyGoals.Progress
	else
		progress = {}
	end
	local result = {}
	for _, dailyGoal in ipairs(object.DailyGoals or {}) do
		local currentDailyGoal = dailyGoal
		if dailyGoal.DailyHunt then
			local dailyHunt = object:GetDailyHunt(rounded)
			currentDailyGoal = table.clone(dailyGoal)
			currentDailyGoal.RequiredCount = dailyHunt.Count
			currentDailyGoal.GoalText = string.format("KILL %d %s", dailyHunt.Count, string.upper(dailyHunt.Plural))
		end
		table.insert(
			result,
			goalRow(object, "Daily", dailyGoal.GoalId, currentDailyGoal, progress[dailyGoal.GoalId] or {})
		)
	end
	return result
end

function View.ClaimedCount(list)
	local count2 = 0
	for _, item in ipairs(list) do
		if item.Claimed then
			count2 += 1
		end
	end
	return count2
end

function View.ActionConfirmed(object, kind: string, p, p2, p3, p4)
	local row = p2.Row or {}
	local row2 = p3.Row or {}
	if kind == "HW26Buy" then
		local boughtCount = object:GetBoughtCount(row.Bought, p)
		return object:GetBoughtCount(row2.Bought, p) > boughtCount
	elseif kind == "HW26Contribute" then
		return View.Rank(row2, object) > View.Rank(row, object)
			or count(row2.RankContributed) > count(row.RankContributed) -- inferred equivalent call
	elseif kind == "HW26Claim" then
		local list
		if p.Kind == "Daily" then
			list = View.DailyRows(object, p3.Data, p4)
		else
			list = View.TrailRows(object, p3.Data)
		end
		for _, item in ipairs(list) do
			if item.Id == p.Id then
				return item.Claimed
			end
		end
	end
	return false
end

return View