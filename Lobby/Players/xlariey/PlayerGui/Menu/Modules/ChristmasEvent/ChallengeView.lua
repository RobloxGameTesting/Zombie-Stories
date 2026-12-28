local View = require("./View")
local ChallengeView = {}

function ChallengeView.Locked(reward, p): boolean
	return reward.UnlockTimestamp ~= nil and p < reward.UnlockTimestamp
end

function ChallengeView.LockText(time): string
	return string.upper(os.date("!%b %d", time))
end

local function snowflakes(state, p) -- 2 equivalent calls inferred from this helper
	state.Key = p.DataStoreKey
	state.Reward.Kind = "Snowflakes"
	return state
end

function ChallengeView.DailyRows(p, p2, p3, p4)
	local sum = p3 + p4 * p.SecondsPerDay
	local dailyRows = View.DailyRows(p, p2, sum)
	for _, state in dailyRows do
		snowflakes(state, p) -- inferred equivalent call
		state.Day = math.floor(sum / p.SecondsPerDay)
	end
	return dailyRows
end

function ChallengeView.EventRows(data, p, p2, p3)
	local uniqueAwards = p.Stats and p.Stats.UniqueAwards
	local uniqueAward = uniqueAwards and uniqueAwards[data.DataStoreKey] or {}
	local states = {}
	for _, reward in data.Rewards do
		local rewardId = reward.RewardId
		local state = View.GoalRow(data, "Trail", rewardId, reward, uniqueAward[rewardId] or {})
		snowflakes(state, data) -- inferred equivalent call
		state.Locked = ChallengeView.Locked(reward, p2 + p3 * data.SecondsPerDay)
		if state.Locked then
			state.Button = { State = "Locked", Text = ChallengeView.LockText(reward.UnlockTimestamp) }
		end
		table.insert(states, state)
	end
	return states
end

function ChallengeView.AllDailiesClaimed(list, p): boolean
	if #list == 0 or p and p.Kind == "Daily" then
		return false
	end
	for _, item in list do
		if not item.Claimed then
			return false
		end
	end
	return true
end

function ChallengeView.IsClaimed(p, data)
	if data.Kind == "Daily" then
		local v = p.EventCurrency and p.EventCurrency[data.Key]
		local dailyGoals = v and v.DailyGoals
		local progress = dailyGoals and dailyGoals.Day == data.Day and dailyGoals.Progress
		return progress and progress[data.Id] and progress[data.Id].claimed == true or false
	end
	local uniqueAwards = p.Stats and p.Stats.UniqueAwards
	local uniqueAward = uniqueAwards and uniqueAwards[data.Key]
	return uniqueAward and uniqueAward[data.Id] and uniqueAward[data.Id].rewarded == true or false
end

function ChallengeView.ResetText(a, b): string
	local seconds = View.DailyResetIn(a, b)
	return string.format(
		"RESETS IN %02d:%02d:%02d",
		math.floor(seconds / 3600),
		math.floor(seconds / 60) % 60,
		seconds % 60
	)
end

return ChallengeView