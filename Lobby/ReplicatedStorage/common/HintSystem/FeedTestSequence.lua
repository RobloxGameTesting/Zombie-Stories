local FeedTestSequence = {}

FeedTestSequence.MODES = { "info", "success", "error", "important", "banner", "keyed", "spam", "all" }

local alls = {}

function alls.info(p)
	p.hint({ message = "Hold this button to go into third person" })
end

function alls.success(p)
	p.status({ type = 1, message = "Loadout saved" })
end

function alls.error(p)
	p.status({ type = 0, message = "Failed to join server" })
end

function alls.important(p)
	p.hint({ message = "Double Z$ weekend starts now!", kind = "important" })
end

function alls.banner(p, callback)
	p.banner({ type = 0, header = "SALE", message = "Shop restocked" })
	callback(0.6)
	p.banner({
		type = 0,
		header = "SHOP RESTOCK",
		message = "The shop has restocked with new weapons, ammo and armor before the next wave begins",
	})
end

function alls.keyed(p, callback)
	for i = 5, 1, -1 do
		p.hint({ key = "feedtest_vote", message = `Mission vote ends in {i}`, duration = 0 })
		callback(1)
	end

	p.hint({
		key = "feedtest_vote",
		message = "Mission vote closed",
		duration = 1.5,
		kind = "success",
	})
end

local function burst(p, count: number, flag: boolean)
	for i = 1, count do
		if flag and i % 3 == 0 then
			p.hint({ message = "Not enough Z$", kind = "error" })
		else
			p.hint({ message = `Feed burst message {i}` })
		end
	end
end

function alls.spam(p)
	burst(p, 10, true)
end

function alls.all(p, callback)
	alls.info(p, callback)
	callback(0.6)
	alls.success(p, callback)
	callback(0.6)
	alls.error(p, callback)
	callback(0.6)
	alls.important(p, callback)
	callback(0.6)
	alls.banner(p, callback)
	callback(5.5)
	alls.keyed(p, callback)
	callback(2.5)
	burst(p, 6, false)
end

function FeedTestSequence.IsMode(key: string?): boolean
	return key ~= nil and alls[key] ~= nil
end

function FeedTestSequence.Run(value: string?, p, callback)
	local all = alls[value or "all"] or alls.all
	all(p, callback)
end

return FeedTestSequence