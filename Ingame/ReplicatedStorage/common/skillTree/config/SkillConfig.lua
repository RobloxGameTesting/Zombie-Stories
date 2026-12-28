local SkillTypes = require("./SkillTypes")
local CoreSkills = require("./CoreSkills")
local CombatSkills = require("./CombatSkills")
local SurvivalSkills = require("./SurvivalSkills")
local SkillLayout = require("./SkillLayout")

local skills = {}

local orderedSkills = {}

local function registerSkills(skills2)
	for _, skill in skills2 do
		if skills[skill.id] then
			warn(`Duplicate skill ID: {skill.id}`)
		end
		skills[skill.id] = skill
		table.insert(orderedSkills, skill)
	end
end

registerSkills(CoreSkills)
registerSkills(CombatSkills)
registerSkills(SurvivalSkills)

local SkillConfig = {}
SkillConfig.skills = skills
SkillConfig.orderedSkills = orderedSkills

SkillConfig.layout = SkillLayout

function SkillConfig.getSkill(key: string)
	return skills[key]
end

function SkillConfig.getSkillsByBranch(branch: string)
	local skills2 = {}
	for _, skill in skills do
		if skill.branch == branch then
			table.insert(skills2, skill)
		end
	end
	return skills2
end

function SkillConfig.getSkillsByTier(branch: string, tier: number)
	local skills2 = {}
	for _, skill in skills do
		if skill.branch == branch and skill.tier == tier then
			table.insert(skills2, skill)
		end
	end
	return skills2
end

function SkillConfig.getAllSkillIds()
	local allSkillIds = {}
	for allSkillId in skills do
		table.insert(allSkillIds, allSkillId)
	end
	return allSkillIds
end

function SkillConfig.getTierRequiredCount(branch: string, tier: number)
	for _, skill in skills do
		if skill.branch == branch and skill.tier == tier + 1 and skill.requirements then
			for _, requirement in skill.requirements.requirements do
				if requirement.type == "tier" and requirement.tier == tier then
					return requirement.count or 4
				end
			end
		end
	end
	return 4
end

function SkillConfig.countSkillsAtTier(branch: string, tier: number, byId)
	local sum = 0
	for _, skill in skills do
		if skill.branch == branch and skill.tier == tier then
			sum += byId[skill.id] or 0
		end
	end
	return sum
end

return SkillConfig