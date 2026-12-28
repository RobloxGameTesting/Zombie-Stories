local EconomyConfig = {}

EconomyConfig.HEARTBEAT_INTERVAL = 60
EconomyConfig.MAX_SCORE_PER_INTERVAL = 100
EconomyConfig.SP_XP_PER_MAX_SCORE = 50
EconomyConfig.SP_XP_PER_SP = 600

EconomyConfig.BASE_SP_CAP = 20
EconomyConfig.BASE_DAILY_EARN_CAP = 5
EconomyConfig.DAILY_QUEST_SP = 1
EconomyConfig.DAILY_QUESTS_WITH_SP = 2
EconomyConfig.WEEKLY_QUEST_SP = 1
EconomyConfig.WEEKLY_QUESTS_WITH_SP = 1

EconomyConfig.XP_BOOST_PER_PRESTIGE = 0.03
EconomyConfig.MAX_XP_BOOST = 0.25

EconomyConfig.RESPEC_ZBUCKS_COST = 500

EconomyConfig.SKILL_TREE_VERSION = 1

EconomyConfig.IS_BETA = true

function EconomyConfig.getPrestigeStats(count: number)
	local BASE_SP_CAP = EconomyConfig.BASE_SP_CAP
	local BASE_DAILY_EARN_CAP = EconomyConfig.BASE_DAILY_EARN_CAP

	for i = 1, count do
		if i <= 5 then
			BASE_SP_CAP += 2
			BASE_DAILY_EARN_CAP += 1
		elseif i <= 15 then
			BASE_SP_CAP += 4
		else
			BASE_SP_CAP += 2
			BASE_DAILY_EARN_CAP += 1
		end
	end

	return {
		spCap = BASE_SP_CAP,
		dailyEarnCap = math.max(BASE_DAILY_EARN_CAP, 10),
	}
end

function EconomyConfig.getPrestigeZBucksCost(x: number): number
	return x * 500 + 1000
end

return EconomyConfig