local module = require(
	if script then game:GetService("ReplicatedStorage").common.ZS_Shared.EventFloors else "../../../../../../../common/shared/ZS_Shared/EventFloors"
)

local View = {}

View.Rules = module

function View.FormatInteger(value): string
	local rounded = math.floor(tonumber(value) or 0)
	local text = tostring(math.abs(rounded))
	local text2 = text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return (rounded < 0 and "-" or "") .. text2
end

function View.CountText(a, b)
	return View.FormatInteger(a) .. "/" .. View.FormatInteger(b)
end

function View.Row(a, b)
	return module.Row(a, b)
end

function View.FloorTitle(p): string
	return "FLOOR " .. tostring(p)
end

function View.Kicker(floor): string
	return "FLOOR " .. tostring(floor) .. " REWARD"
end

function View.FloorRows(p, p2)
	local current = module.Current(p, p2)
	local result = {}
	for i = #p2.Floors, 1, -1 do
		local floor = p2.Floors[i]
		local buttonState = module.ButtonState(p, p2, i)
		table.insert(result, {
			Floor = i,
			Current = i == current,
			Claimed = buttonState == "Claimed",
			Locked = buttonState == "Locked",
			Boss = floor.Boss == true,
			CountText = View.CountText(module.DoneCount(p, p2, i), #floor.Challenges),
			Rewards = View.RewardBoxes(p2, i),
		})
	end
	return result
end

function View.StatusPill(p, p2, key): string?
	local buttonState = module.ButtonState(p, p2, key)
	if buttonState == "Claimed" then
		return "COMPLETED"
	elseif buttonState == "Locked" then
		return "LOCKED"
	elseif p2.Floors[key].Boss then
		return "BOSS FLOOR"
	end
	return nil
end

function View.Challenges(p, p2, key)
	local result = {}
	for index, challenge in ipairs(p2.Floors[key].Challenges) do
		local current = module.ChallengeCount(p, p2, key, challenge)
		table.insert(result, {
			Index = index,
			Id = challenge.Id,
			Text = challenge.Text,
			Current = current,
			Required = challenge.Required,
			Done = current >= challenge.Required,
			CountText = View.CountText(current, challenge.Required),
		})
	end
	return result
end

function View.RewardBoxes(p, key)
	local result = {}
	for _, reward in ipairs(p.Floors[key].Rewards) do
		if reward.Kind == "ZBucks" then
			table.insert(result, { Kind = "ZBucks", Text = View.FormatInteger(reward.Amount), Amount = reward.Amount })
		else
			table.insert(result, { Kind = "Item", ItemId = reward.ItemId })
		end
	end
	return result
end

function View.Claim(p, p2, floor, flag, flag2)
	local state = module.ButtonState(p, p2, floor)
	local shown = not flag2 and "Loading" or flag and "Claiming" or state
	return {
		Floor = floor,
		Kicker = View.Kicker(floor),
		Task = if flag2 then module.TaskText(p, p2, floor) else "Loading your floors",
		State = state,
		Shown = shown,
		ButtonText = module.ButtonText(shown),
		Claimable = flag2 and not flag and state == "Claim",
		Rewards = View.RewardBoxes(p2, floor),
	}
end

function View.Timer(p, p2, flag): string
	local seconds = math.max(0, math.floor(p.EndTimestamp - p2))
	if seconds <= 0 then
		return "EVENT CLOSED"
	end
	local days = math.floor(seconds / 86400)
	local seconds2 = seconds % 86400
	local hours = math.floor(seconds2 / 3600)
	local minutes = math.floor(seconds2 % 3600 / 60)
	if flag then
		if days > 0 then
			return string.format("%dD %02dH", days, hours)
		end
		return string.format("%02dH %02dM", hours, minutes)
	end
	local text = string.format("%02d:%02d:%02d", hours, minutes, seconds2 % 60)
	return "ENDS IN " .. (if days > 0 then string.format("%dD %s", days, text) else text)
end

function View.IsUrgent(p, p2): boolean
	return p.EndTimestamp - p2 <= 86400
end

function View.ZPriceText(p)
	return "Z$ " .. View.FormatInteger(p)
end

function View.NeedMoreText(p)
	return "YOU NEED " .. View.FormatInteger(p) .. " MORE"
end

function View.BundleVisible(p): boolean
	return type(p) == "table" and type(p.ProductId) == "number" and p.ProductId > 0
end

function View.ShopEntries(p, callback, callback2)
	local list = {}
	local list2 = {}
	for index, entry in ipairs(p.Shop.Items) do
		if entry.Currency == "Robux" then
			local bundle = callback(entry.BundleId)
			if View.BundleVisible(bundle) then
				table.insert(list, { Index = index, Entry = entry, Currency = "Robux", Bundle = bundle })
			end
		elseif
			entry.Currency == "ZBucks"
			and callback2(entry.ItemId)
			and type(entry.Price) == "number"
			and entry.Price > 0
		then
			table.insert(list2, { Index = index, Entry = entry, Currency = "ZBucks" })
		end
	end

	local guiObjects = {}
	for _, list3 in { list, list2 } do
		for _, guiObject in ipairs(list3) do
			table.insert(guiObjects, guiObject)
			guiObject.LayoutOrder = #guiObjects
		end
	end
	return guiObjects
end

function View.Featured(p, callback)
	local v = p.FeaturedBundleId and callback(p.FeaturedBundleId)
	return if View.BundleVisible(v) then v else nil
end

function View.ActionConfirmed(kind: string, p, data, data2)
	if kind == "TG26Claim" then
		return module.IsClaimed(data2.Row, p) and not module.IsClaimed(data.Row, p)
	elseif kind == "TG26Buy" then
		return (data2.InventoryCount or 0) > (data.InventoryCount or 0)
			or (tonumber(data2.ZBucks) or 0) < (tonumber(data.ZBucks) or 0)
	end
	return false
end

return View