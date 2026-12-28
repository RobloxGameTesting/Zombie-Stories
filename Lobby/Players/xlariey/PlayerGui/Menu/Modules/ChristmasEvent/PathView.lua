local View = require("./View")
local PathView = {}

function PathView.Layout(p, data)
	local state = { Cells = {}, Bands = {}, Links = {}, Rows = 0, Columns = 0 }
	local sum = data.Tile + data.TileGap
	local names = {}
	local function place(text, name)
		local v = string.byte(text) - 65 + 1
		local number = tonumber(string.sub(text, 2))
		state.Rows = math.max(state.Rows, v)
		state.Columns = math.max(state.Columns, number)
		state.Cells[text] = { X = data.MapLeft + (number - 1) * sum, Y = data.MapTop + (v - 1) * sum }
		if name then
			names[v] = name
		end
	end
	place(p.Hub)
	for _, node in p.Nodes do
		place(node.Id, node.Branch)
	end
	state.Width = data.MapLeft + state.Columns * sum + 6
	state.Height = data.MapTop + state.Rows * sum + data.MapLabel
	local band
	for i = 1, state.Rows do
		if names[i] ~= (band and band.Name) then
			local top = if i == 1 then 0 else data.MapTop + (i - 1) * sum - data.TileGap / 2
			if band then
				band.Height = top - band.Top
			end
			band = { Name = names[i], Top = top, Height = state.Height - top }
			table.insert(state.Bands, band)
		end
	end
	for _, node in p.Nodes do
		for _, Require in node.Requires do
			if Require == p.Hub or Require < node.Id then
				table.insert(state.Links, { Require, node.Id })
			end
		end
	end
	return state
end

function PathView.Status(p, p2, p3, p4, p5)
	local canUnlock, v, v2 = p.CanUnlock(p2, p3, p4, p5)
	if canUnlock then
		return "Next", 0
	end
	if v2 then
		return "Next", v2
	end
	return v == "AlreadyOwned" and "Owned" or "Locked", 0
end

function PathView.LinkColor(list, dict, p)
	local v = list[1] == p or dict[list[1]]
	local v2 = list[2] == p or dict[list[2]]
	return v and v2 and "Gold" or (v or v2) and "LinkNext" or "LinkLocked"
end

function PathView.Counts(p, byId)
	local count = 0
	for _, node in p.Nodes do
		if byId[node.Id] then
			count += 1
		end
	end
	return count, #p.Nodes
end

function PathView.Reward(p, dict, player, p2)
	local reward = p.Reward
	if reward.ZBucks then
		return {
			Kind = "ZBucks",
			Name = View.FormatInteger(reward.ZBucks) .. " Z$",
			Currency = "ZBucks",
			Amount = reward.ZBucks,
			Base = "",
			Tradeable = false,
		}
	end
	local entry = dict[reward.ItemId]
	local v = entry and dict[entry.BaseWeaponId]
	return {
		Kind = reward.ItemId and "Item" or reward.CharmItemId and "Charm" or "Crate",
		Name = if entry then entry.Name
			elseif p2 then p2.Alias
			elseif player then player.DisplayName
			else reward.CrateRarity or reward.CharmItemId or reward.ItemId,
		Rarity = if entry then entry.Rarity else p2 and "Exclusive" or reward.CrateRarity,
		Base = if v then v.Name elseif entry then entry.Slot else p2 and "Charm" or "",

		Tradeable = entry ~= nil,
		Image = if p2 then p2.Image elseif player then player.ImageId else nil,
	}
end

function PathView.Panel(p, reward, state, p2: number)
	local isGate = p.Kind == "gate"
	local state2 = { Name = reward.Name, State = string.upper(state), Reward = reward }
	if state == "Owned" then
		state2.Status = isGate and "GATE OPEN" or "UNLOCKED"
	elseif state == "Locked" then
		state2.Status = "LOCKED"
		state2.Hint = "Unlock a tile next to this one first."
	elseif p2 > 0 then
		state2.Action = "NEED " .. View.FormatInteger(p2) .. " MORE"
		state2.Challenges = p.Currency == "Snowflakes"
	else
		state2.Action = isGate and "OPEN GATE" or "UNLOCK"
	end
	return state2
end

function PathView.Confirm(data, p): string
	local text = View.FormatInteger(data.Cost) .. (data.Currency == "ZBucks" and " Z$" or " Snowflakes")

	if data.Reward.ZBucks then
		return ("Unlock %s for %s?"):format(p, text)
	end
	return ('Unlock "%s" for %s?'):format(p, text)
end

function PathView.ScrollTarget(p, p2, callback)
	if p2 then
		return p2
	end
	local foundNode
	for _, node in p.Nodes do
		if (not foundNode or node.Step < foundNode.Step) and callback(node) == "Next" then
			foundNode = node
		end
	end
	return if foundNode then foundNode.Id else p.Hub
end

function PathView.Scroll(data, key, p, p2, p3): (number, number)
	local cell = data.Cells[key]
	return
		math.clamp(cell.X + (p.Tile - p2) / 2, 0, math.max(0, data.Width - p2)),
		math.clamp(cell.Y + (p.Tile - p3) / 2, 0, math.max(0, data.Height - p3))
end

function PathView.Transform(p, p2, p3, p4, p5: number, vector, vector_2, vector_3): (number, number)
	local ratio = p5 / p4
	local value = (vector.X + vector_2.X) * ratio - vector_3.X
	local value2 = (vector.Y + vector_2.Y) * ratio - vector_3.Y
	return math.clamp(value, 0, math.max(0, p.Width * p3 / p.Height * p5 - p2)), math.clamp(value2, 0, p3 * (p5 - 1))
end

return PathView