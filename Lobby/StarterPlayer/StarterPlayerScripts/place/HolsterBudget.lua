local HolsterBudget = {}
HolsterBudget.__index = HolsterBudget
HolsterBudget.Tiers = {
	{ name = "Minimal", models = 1, effects = 1, downFPS = 0, up = 2 },
	{ name = "Low", models = 3, effects = 2, downFPS = 50, down = 1, up = 3 },
	{ name = "MediumLean", models = 5, effects = 2, downFPS = 55, down = 2, up = 6 },
	{ name = "MediumReduced", models = 5, effects = 3, downFPS = 55, down = 3, up = 7 },
	{ name = "Medium", models = 5, effects = 5, downFPS = 55, down = 4, up = 8 },
	{ name = "HighLean", models = 10, effects = 2, downFPS = 55, down = 3, up = 7 },
	{ name = "HighReduced", models = 10, effects = 3, downFPS = 55, down = 6, up = 8 },
	{ name = "High", models = 10, effects = 5, downFPS = 55, down = 7 },
}

function HolsterBudget.new()
	return setmetatable({
		tier = 5,
		qualityCeiling = nil,
		fps = 0,
		elapsed = 0,
		frames = 0,
		warmup = 8,
		good = 0,
		bad = 0,
		activeTime = 0,
		upgradeAfter = 0,
		models = { members = {}, seen = {}, nextChange = 0 },
		effects = { members = {}, seen = {}, nextChange = 0 },
	}, HolsterBudget)
end

function HolsterBudget:SingleSkin()
	return self.severe or self.qualityCeiling == "Low" and self.tier == 1
end

function HolsterBudget:ModelLimit()
	local models = HolsterBudget.Tiers[self.tier].models
	if self.severe then
		return 1
	end
	if self:SingleSkin() then
		return 3
	end
	if self.qualityCeiling == "Low" then
		return math.min(models, 3)
	end
	if self.qualityCeiling == "Medium" then
		return math.min(models, 5)
	end
	return models
end

function HolsterBudget:EffectLimit()
	local effects = HolsterBudget.Tiers[self.tier].effects
	if self.severe or self.qualityCeiling == "Low" then
		return 0
	elseif self.qualityCeiling == "Medium" then
		return math.min(effects, 2)
	end
	return effects
end

function HolsterBudget:Pause()
	self.elapsed, self.frames, self.good, self.bad = 0, 0, 0, 0
	self.warmup = math.max(self.warmup, 3)
end

function HolsterBudget:Sample(p: number)
	if p <= 0 or p ~= p then
		return
	end
	if p > 0.5 then
		self:Pause()
		return
	end
	self.activeTime += p
	if self.warmup > 0 then
		self.warmup -= p
		return
	end
	self.elapsed += p
	self.frames += 1
	if self.elapsed < 2 then
		return
	end
	local elapsed = self.elapsed
	self.fps = self.frames / elapsed
	self.elapsed, self.frames = 0, 0
	local tier = HolsterBudget.Tiers[self.tier]
	self.bad = if self.fps < tier.downFPS then self.bad + elapsed else 0
	self.good = if self.fps >= 57 then self.good + elapsed else 0
	if self.bad >= 3.9 and tier.down then
		self.tier = tier.down

		self.upgradeAfter = self.activeTime + 120
		self.good, self.bad = 0, 0
	elseif self.good >= 20 and tier.up and self.activeTime >= self.upgradeAfter then
		self.tier = tier.up
		self.good, self.bad = 0, 0
		self.upgradeAfter = self.activeTime + 30
	end
end

local function score(p) -- 4 equivalent calls inferred from this helper
	return p.distance + (p.edgePenalty or 0)
end

local function closer(a, b): boolean
	local visibility, visibility2 = a.visibility or 0, b.visibility or 0
	if visibility ~= visibility2 then
		return visibility < visibility2
	end
	local score2 = score(a) -- inferred equivalent call
	local score3 = score(b) -- inferred equivalent call
	return score2 < score3 or score2 == score3 and a.id < b.id
end
HolsterBudget.Closer = closer

local function selectNearest(state, items, limit, challengedAt, p, p2, p3)
	local dict = {}
	local list = {}
	for _, item in items do
		local key = item.key
		local visibility = item.visibility or 0
		local flag = visibility <= (if p3 then 0 else 1)
		if flag then
			state.seen[key] = challengedAt
		end
		local v = state.members[key] and challengedAt - (state.seen[key] or -math.huge) < (if p3 then 0.5 else 0.75)
		local v2 = if state.members[key] then p2 else p
		if v2 >= item.distance and (flag or v) then
			dict[key] = item
			table.insert(list, item)
		end
	end
	table.sort(list, closer)
	local list2 = {}
	for k in state.members do
		if dict[k] then
			table.insert(list2, dict[k])
		else
			state.members[k] = nil
		end
	end

	for k in state.seen do
		if not dict[k] then
			state.seen[k] = nil
		end
	end
	table.sort(list2, closer)
	while limit < #list2 do
		state.members[table.remove(list2).key] = nil
	end

	local challenger
	local v = limit - #list2
	local count = 0
	for _, item in list do
		if state.members[item.key] or (item.visibility or 0) > (if p3 then 0 else 1) then
			continue
		end
		if v > 0 then
			state.members[item.key] = challengedAt
			v -= 1
		else
			local item2 = list2[#list2]
			if not item2 or (item.visibility or 0) > (item2.visibility or 0) then
				break
			end
			local flag = (item.visibility or 0) < (item2.visibility or 0)
			local flag2 = (item.visibility or 0) == 0 and item.distance <= 20
			local v2 = if flag2 or p3 then 2 else math.max(6, item2.distance * 0.2)
			if not flag and score(item) + v2 >= score(item2) then -- inferred equivalent call
				break
			end
			if not flag and not flag2 then
				challenger = item.key
				if state.challenger ~= challenger then
					state.challengedAt = challengedAt
				end

				if
					challengedAt - state.challengedAt < (if p3 then 0.25 else 1.5)
					or not p3 and challengedAt - state.members[item2.key] < 3
					or challengedAt < state.nextChange
				then
					break
				end

				challenger = nil
			end
			state.members[table.remove(list2).key] = nil
			state.members[item.key] = challengedAt
			state.nextChange = challengedAt + 0.25
			count += 1

			if count >= 3 or not flag then
				break
			end
		end
	end
	state.challenger = challenger
	local nearest = {}
	for k in state.members do
		nearest[k] = true
	end
	return nearest
end

function HolsterBudget:Select(items, challengedAt)
	local nearest = selectNearest(self.models, items, self:ModelLimit(), challengedAt, 80, 100, false)
	local list = {}
	for _, item in items do
		if nearest[item.key] then
			table.insert(list, item)
		end
	end
	local nearest2 = selectNearest(self.effects, list, self:EffectLimit(), challengedAt, 35, 45, true)
	return nearest, nearest2
end

function HolsterBudget:Forget(challenger)
	for _, v in { self.models, self.effects } do
		v.members[challenger], v.seen[challenger] = nil, nil
		if v.challenger == challenger then
			v.challenger = nil
		end
	end
end

return HolsterBudget