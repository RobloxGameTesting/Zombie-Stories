local View = require("./View")
local RollView = {}

function RollView.Percent(weight, p)
	local text = string.format("%.4f", weight * 100 / p)
	while string.sub(text, -1) == "0" and not string.match(text, "%.%d%d$") do
		text = string.sub(text, 1, -2)
	end
	return text .. "%"
end

function RollView.Key(data)
	return data.ItemId or data.CharmItemId or "Z" .. data.ZBucks
end

function RollView.TileOdds(data, items, p)
	local key = RollView.Key(data)
	for _, item in items do
		if RollView.Key(item) == key then
			return { Text = RollView.Percent(item.Weight, p), Boosted = item.Weight > data.Weight, Owned = false }
		end
	end
	return { Text = "OWNED", Owned = true, Boosted = false }
end

function RollView.Name(data, byItemId, byCharmItemId)
	if data.ItemId then
		return byItemId[data.ItemId].Name
	elseif data.CharmItemId then
		return byCharmItemId[data.CharmItemId].Alias
	end
	return View.FormatInteger(data.ZBucks) .. " Z$"
end

function RollView.LuckText(x): string
	local v = x * 100
	if v == 0 or v >= 1 then
		return string.format("+%d%%", math.round(v))
	end
	return string.format("+%.2f%%", v)
end

function RollView.GuaranteeText(p): string
	return "EXCLUSIVE SKIN OR OUTFIT GUARANTEED " .. (p == 1 and "ON YOUR NEXT ROLL" or string.format("IN %d ROLLS", p))
end

function RollView.Button(flag, flag2, p, p2)
	if not flag then
		return { State = "Loading", Text = "LOADING" }
	elseif flag2 then
		return { State = "Busy", Text = "ROLLING" }
	elseif p < p2 then
		return { State = "Short", Text = View.NeedMoreText(p2 - p), Need = p2 - p }
	end
	return { State = "Ready", Text = "ROLL" }
end
function RollView.Copy(p, p2)
	local set = {}
	for _, keys in p.Loadout and p.Loadout.Classes or {} do
		for _, key in keys do
			set[key] = true
		end
	end
	local v = { Owned = 0 }
	for k, guids in p.Inventory or {} do
		if guids[1] == p2 then
			v.Owned += 1
			local tradable = guids[2] == 1

			if not set[k] and type(guids[3]) == "string" and (not v.Guid or v.Tradable and not tradable) then
				v.Guid = guids[3]
				v.Tradable = tradable
			end
		end
	end
	v.State = v.Owned == 0 and "None" or v.Guid and "Ready" or "Equipped"
	return v
end

function RollView.GiveText(p, p2): string
	return string.format(
		'Give your "%s" to Saint Nick?\nYou lose this %s copy for good.',
		p,
		p2.Tradable and "tradeable" or "untradeable"
	)
end

function RollView.Fillers(items, data, p: number, object: Random)
	local list = {}
	for _, item in items do
		if item.Tier ~= "Jackpot" and item.Tier ~= "ZBucks" and RollView.Key(item) ~= RollView.Key(data) then
			table.insert(list, item)
		end
	end
	local result = {}
	for _ = 1, math.min(p, #list) do
		table.insert(result, table.remove(list, object:NextInteger(1, #list)))
	end
	return result
end

return RollView