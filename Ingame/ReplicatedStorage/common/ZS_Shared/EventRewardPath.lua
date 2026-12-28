local EventRewardPath = {}

function EventRewardPath.Get(p, id)
	for _, node in ipairs(p.RewardPath.Nodes) do
		if node.Id == id then
			return node
		end
	end
	return nil
end

function EventRewardPath.CanUnlock(p, dict, id, byCurrency)
	local node = EventRewardPath.Get(p, id)
	if not node then
		return false, "UnknownNode"
	end
	if dict[id] then
		return false, "AlreadyOwned"
	end
	local found = false
	for _, Require in ipairs(node.Requires) do
		if Require == p.RewardPath.Hub or dict[Require] then
			found = true
			break
		end
	end
	if not found then
		return false, "Locked"
	end
	for _, key in ipairs(node.RequiresAll or {}) do
		if not dict[key] then
			return false, "Locked"
		end
	end
	local difference = node.Cost - (byCurrency[node.Currency] or 0)
	if difference > 0 then
		return false, "Need" .. node.Currency, difference
	end
	return true
end

function EventRewardPath.Apply(self, key)
	self[key] = true
	return self
end

function EventRewardPath.RouteTo(p, id)
	local node = EventRewardPath.Get(p, id)
	if not node then
		return nil
	end
	local idSet = {}
	local function walk(props)
		while props.Step > 1 do
			local foundNode
			for _, Require in ipairs(props.Requires) do
				local node = EventRewardPath.Get(p, Require)
				if node and node.Step == props.Step - 1 then
					foundNode = node
					break
				end
			end
			assert(foundNode, "Missing route to " .. props.Id)
			idSet[foundNode.Id] = true
			props = foundNode
		end
	end
	walk(node)
	for _, id2 in ipairs(node.RequiresAll or {}) do
		walk(EventRewardPath.Get(p, id2))
		idSet[id2] = true
	end
	return idSet
end

local list = { "D2", "D3", "D4", "D5", "E4", "F4", "F5", "F6", "F7" }

function EventRewardPath.Preset(p, id)
	local result = {}
	if id == "mid" then
		for _, item in ipairs(list) do
			result[item] = true
		end
	elseif id == "max" then
		for _, node in ipairs(p.RewardPath.Nodes) do
			result[node.Id] = true
		end
	elseif id ~= "empty" then
		return EventRewardPath.RouteTo(p, id)
	end
	return result
end

function EventRewardPath.Validate(value)
	local rewardPath = value.RewardPath
	local idSet = { [rewardPath.Hub] = true }
	for _, node in ipairs(rewardPath.Nodes) do
		if idSet[node.Id] or node.Cost <= 0 or node.Cost % 1 ~= 0 or node.Step < 1 then
			return false, node.Id
		end

		local reward = node.Reward or {}
		if not (reward.ItemId or reward.CharmItemId or reward.CrateRarity or reward.ZBucks) then
			return false, node.Id
		end

		if
			reward.ZBucks ~= nil
			and (
				node.Currency == "ZBucks"
				or type(reward.ZBucks) ~= "number"
				or reward.ZBucks <= 0
				or reward.ZBucks % 1 ~= 0
			)
		then
			return false, node.Id
		end

		idSet[node.Id] = true
	end
	for _, node in ipairs(rewardPath.Nodes) do
		local v = false
		for _, Require in ipairs(node.Requires) do
			if not idSet[Require] then
				return false, node.Id
			end
			local node2 = EventRewardPath.Get(value, Require)
			local step = if node2 then node2.Step else 0
			if math.abs(step - node.Step) > 1 then
				return false, node.Id
			end
			v = v or step == node.Step - 1
		end
		if not v then
			return false, node.Id
		end
		for _, id in ipairs(node.RequiresAll or {}) do
			if not idSet[id] or id == node.Id then
				return false, node.Id
			end
		end
	end
	return true
end

return EventRewardPath