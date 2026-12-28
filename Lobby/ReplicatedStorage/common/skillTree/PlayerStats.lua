local SkillConfig = require("./config/SkillConfig")
local StatConfig = require("./config/StatConfig")

local PlayerStats = {}

PlayerStats.Stats = StatConfig

local dict = {}
for k in StatConfig do
	dict[k] = {}
end

for _, orderedSkill in SkillConfig.orderedSkills do
	for _, modifier in orderedSkill.modifiers or {} do
		local list = dict[modifier.stat]
		if list then
			table.insert(list, { skillId = orderedSkill.id, perRank = modifier.perRank, when = modifier.when })
		else
			warn(`[PlayerStats] skill {orderedSkill.id} modifies unknown stat {modifier.stat}`)
		end
	end
end

function PlayerStats.getContributions(key: string)
	return dict[key] or {}
end

local function holds(byWhen, when: string): boolean -- 1 equivalent call inferred from this helper
	if not byWhen then
		return false
	end
	local fn = byWhen[when]
	if type(fn) == "function" then
		fn = fn()
		byWhen[when] = fn
	end
	return fn == true
end

function PlayerStats.fromSkills(key: string, callback, p, p2: number?)
	local entry = StatConfig[key]
	if not entry then
		error(`[PlayerStats] unknown stat {key}`, 2)
	end
	local v = p2 or entry.base
	for _, v2 in dict[key] do
		local result = callback(v2.skillId)

		if result ~= 0 and (not v2.when or holds(p, v2.when)) then -- inferred equivalent call
			if entry.multiply then
				v *= 1 + v2.perRank * result
			else
				v += v2.perRank * result
			end
		end
	end
	return if entry.invert then 1 / v else v
end

local list = { "Skills", "Status" }
local dict2 = {}

function PlayerStats.registerSource(key: string, callback)
	if not table.find(list, key) then
		error(`[PlayerStats] unknown source {key}`, 2)
	end
	dict2[key] = callback
end

function PlayerStats.get(p, key: string, p2, p3: number?)
	local entry = StatConfig[key]
	if not entry then
		error(`[PlayerStats] unknown stat {key}`, 2)
	end
	local v = p3 or entry.base
	for _, item in list do
		local fn = dict2[item]
		if fn then
			v = fn(p, key, v, p2)
		end
	end
	return v
end

return PlayerStats