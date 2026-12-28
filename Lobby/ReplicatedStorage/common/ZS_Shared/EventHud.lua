local EventHud = {}

local activeEventIds = { "HALLOWEEN2026", "THANKSGIVING2026", "CHRISTMAS2026" }

local bonuses = { HALLOWEEN2026 = "HW26CandyBonus" }

local function keysFor(event)
	local clientKeys = event.ClientKeys
	return {
		EventId = event.Id,
		Active = clientKeys.Active,
		RunTotal = clientKeys.RunTotal,
		DropToday = clientKeys.DropToday,
		DropCap = clientKeys.DropCap,
		RunCap = clientKeys.RunCap,
		Drop = clientKeys.Drop,
		Bonus = bonuses[event.Id],
		Hud = event.Hud,
		Icon = event.Window and event.Window.CurrencyIcon or nil,
	}
end

function EventHud.ResolveAll(p)
	local activeEventIds2 = p.GetActiveEventIds()
	local all = {}
	for _, activeEventId in ipairs(activeEventIds) do
		local event = p.GetEvent(activeEventId)
		if event and event.ClientKeys and table.find(activeEventIds2, activeEventId) then
			table.insert(all, keysFor(event))
		end
	end
	if #all == 0 then
		table.insert(all, keysFor(p.GetEvent(activeEventIds[1])))
	end
	return all
end

function EventHud.Resolve(p)
	return EventHud.ResolveAll(p)[1]
end

return EventHud