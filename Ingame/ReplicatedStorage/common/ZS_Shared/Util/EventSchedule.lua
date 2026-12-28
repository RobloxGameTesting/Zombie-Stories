local EventSchedule = {}

local function compute(items, p, dict, dict2, callback)
	local keys = {}
	for key, item in pairs(items) do
		if item.ActiveOrder ~= nil and item.Enabled ~= false and (not dict2 or not dict2[key]) then
			local v = dict and dict[key]
			local flag = item.ActiveFrom <= p and callback(item) >= p
			if v == true or v == nil and flag then
				table.insert(keys, key)
			end
		end
	end
	table.sort(keys, function(a, b): boolean
		local activeOrder = items[a].ActiveOrder
		local activeOrder2 = items[b].ActiveOrder
		return if activeOrder == activeOrder2 then a < b else activeOrder < activeOrder2
	end)
	return keys
end

function EventSchedule.ComputeActiveIds(items, p, p2, p3)
	return compute(items, p, p2, p3, function(p)
		return p.ActiveUntil
	end)
end

function EventSchedule.ComputeShopOpenIds(items, p, p2, p3)
	return compute(items, p, p2, p3, function(p)
		return math.max(p.ActiveUntil, p.ShopEndTimestamp or p.ActiveUntil)
	end)
end

return EventSchedule