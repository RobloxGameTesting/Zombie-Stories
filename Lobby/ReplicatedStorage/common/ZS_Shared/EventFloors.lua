local EventFloors = {}

EventFloors.PRESETS = { "fresh", "mid", "ready", "boss", "bossready", "review", "done" }

local function count(p): number -- 3 equivalent calls inferred from this helper
	local number = tonumber(p)
	return if number and number == number and number > 0 and number < math.huge then math.floor(number) else 0
end

local function key(p): string -- 11 equivalent calls inferred from this helper
	return tostring(p)
end

local function isFloor(p, value): boolean -- 2 equivalent calls inferred from this helper
	if type(value) ~= "number" or value ~= value or value % 1 ~= 0 then
		return false
	end
	return value >= 1 and value <= #p.Floors
end

function EventFloors.FloorCount(p)
	return #p.Floors
end

function EventFloors.Ensure(self, p)
	if type(self.EventFloors) ~= "table" then
		self.EventFloors = {}
	end
	local eventFloor = self.EventFloors[p.DataStoreKey]
	if type(eventFloor) ~= "table" then
		eventFloor = {}
		self.EventFloors[p.DataStoreKey] = eventFloor
	end
	local floor = tonumber(eventFloor.Floor)
	if floor and floor == floor and floor >= 1 then
		eventFloor.Floor = math.min(math.floor(floor), #p.Floors + 1)
	else
		eventFloor.Floor = 1
	end

	if type(eventFloor.Progress) ~= "table" then
		eventFloor.Progress = {}
	end
	if type(eventFloor.Claimed) ~= "table" then
		eventFloor.Claimed = {}
	end
	return eventFloor
end

function EventFloors.Row(self, p)
	local eventFloors = type(self) == "table" and self.EventFloors
	local eventFloor = type(eventFloors) == "table" and eventFloors[p.DataStoreKey]
	return if type(eventFloor) == "table" then eventFloor else {}
end

function EventFloors.Current(self, p): number
	local floor = tonumber(self and self.Floor)
	if not floor or floor ~= floor then
		return 1
	end
	return math.clamp(math.floor(floor), 1, #p.Floors + 1)
end

function EventFloors.IsComplete(p, p2): boolean
	return EventFloors.Current(p, p2) > #p2.Floors
end

function EventFloors.IsClaimed(self, p): boolean
	return type(self) == "table" and type(self.Claimed) == "table" and self.Claimed[key(p)] == true -- inferred equivalent call
end

local function saved(p, p2, id) -- 2 equivalent calls inferred from this helper
	local v = type(p.Progress) == "table" and p.Progress[key(p2)] -- inferred equivalent call
	return count(type(v) == "table" and v[id]) -- inferred equivalent call
end

function EventFloors.ChallengeCount(p, p2, key2, challenge)
	if EventFloors.IsClaimed(p, key2) then
		return challenge.Required
	end
	if key2 ~= EventFloors.Current(p, p2) then
		return 0
	end
	return math.min(challenge.Required, saved(p, key2, challenge.Id)) -- inferred equivalent call
end

function EventFloors.DoneCount(p, p2, key2)
	local count2 = 0
	for _, challenge in ipairs(p2.Floors[key2].Challenges) do
		if EventFloors.ChallengeCount(p, p2, key2, challenge) >= challenge.Required then
			count2 += 1
		end
	end
	return count2
end

function EventFloors.IsReady(p, p2, key2)
	return isFloor(p2, key2) -- inferred equivalent call
		and key2 == EventFloors.Current(p, p2)
		and not EventFloors.IsClaimed(p, key2)
		and EventFloors.DoneCount(p, p2, key2) == #p2.Floors[key2].Challenges
end

function EventFloors.Matches(p, challenge, data): boolean
	if type(data) ~= "table" or challenge.Event ~= data.Event or data.IsTutorial == true then
		return false
	end
	if challenge.Scope == "Tower" then
		if data.StoryContext ~= p.TowerContext then
			return false
		end
	elseif challenge.Scope == "AnyStory" then
		if data.IsStory ~= true then
			return false
		end
	else
		return false
	end
	if challenge.Event == "TowerKill" or challenge.Event == "TowerBossKill" then
		return challenge.Class == data.Class
	elseif challenge.Event == "TowerFloorReached" then
		return count(data.Floor) >= challenge.Floor -- inferred equivalent call
	elseif challenge.Event == "StoryEnded" then
		return data.RewardEligible == true and count(data.DifficultyIndex) >= (challenge.MinDifficulty or 0) -- inferred equivalent call
	end
	return challenge.Event == "TowerCleared"
end

function EventFloors.Advance(self, p, data)
	local current = EventFloors.Current(self, p)
	if current > #p.Floors or EventFloors.IsClaimed(self, current) then
		return false
	end
	local amount = if data and data.Amount ~= nil then data.Amount else 1
	if type(amount) ~= "number" or amount ~= amount or amount <= 0 or amount == math.huge or amount % 1 ~= 0 then
		return false
	end
	local flag = false
	for _, challenge in ipairs(p.Floors[current].Challenges) do
		if EventFloors.Matches(p, challenge, data) then
			local saved2 = saved(self, current, challenge.Id) -- inferred equivalent call
			local min = math.min(challenge.Required, saved2 + amount)
			if min ~= saved2 then
				if type(self.Progress) ~= "table" then
					self.Progress = {}
				end

				local v = self.Progress[key(current)] -- inferred equivalent call
				if type(v) ~= "table" then
					v = {}
					self.Progress[key(current)] = v -- inferred equivalent call
				end
				v[challenge.Id] = min
				flag = true
			end
		end
	end
	return flag
end

function EventFloors.CanClaim(p, guiObject, value, flag)
	if not flag then
		return false, guiObject.Text and guiObject.Text.Closed or "The event has ended."
	elseif not isFloor(guiObject, value) then -- inferred equivalent call
		return false, "Unknown floor."
	end
	if EventFloors.IsClaimed(p, value) then
		return false, "Reward already claimed."
	end
	if value ~= EventFloors.Current(p, guiObject) then
		return false, "Claim the earlier floors first."
	end
	if not EventFloors.IsReady(p, guiObject, value) then
		return false, "This floor is not complete yet."
	end
	return true
end

function EventFloors.ApplyClaim(self, p, key2)
	if type(self.Claimed) ~= "table" then
		self.Claimed = {}
	end
	self.Claimed[key(key2)] = true -- inferred equivalent call
	self.Floor = math.max(EventFloors.Current(self, p), key2 + 1)
	return p.Floors[key2].Rewards
end

function EventFloors.ButtonState(p, p2, key2)
	local current = EventFloors.Current(p, p2)
	if EventFloors.IsClaimed(p, key2) or current > key2 then
		return "Claimed"
	elseif current < key2 then
		return "Locked"
	end
	return EventFloors.IsReady(p, p2, key2) and "Claim" or "InProgress"
end

local dict = {
	Locked = "LOCKED",
	InProgress = "IN PROGRESS",
	Claim = "CLAIM",
	Claimed = "CLAIMED",
	Claiming = "CLAIMING",
	Loading = "LOADING",
}

function EventFloors.ButtonText(key2)
	return dict[key2] or ""
end

function EventFloors.TaskText(p, p2, key2)
	local challenges = p2.Floors[key2].Challenges
	if EventFloors.ButtonState(p, p2, key2) == "InProgress" then
		local difference = #challenges - EventFloors.DoneCount(p, p2, key2)
		return difference == 1 and "Finish 1 more challenge" or string.format("Finish %d more challenges", difference)
	end
	if #challenges == 1 then
		return challenges[1].Text
	end
	return string.format("Complete all %d challenges", #challenges)
end

function EventFloors.PendingAutoGrants(p, p2, p3)
	local current = EventFloors.Current(p, p2)
	if p2.EndTimestamp < p3 and EventFloors.IsReady(p, p2, current) then
		return { current }
	end
	return {}
end

local function copyProgress(progress)
	local result = {}
	if type(progress) == "table" then
		for k, item in progress do
			result[k] = if type(item) == "table" then table.clone(item) else item
		end
	end
	return result
end

function EventFloors.IsStaged(self): boolean
	return type(self) == "table" and self.DevStaged == true
end

function EventFloors.MayGrant(self, p): boolean
	if type(self) ~= "table" then
		return true
	elseif type(self.DevGranted) == "table" and self.DevGranted[key(p)] == true then -- inferred equivalent call
		return false
	end
	local devReal = EventFloors.IsStaged(self) and type(self.DevReal) == "table" and self.DevReal
	return not (devReal and type(devReal.Claimed) == "table" and devReal.Claimed[key(p)] == true) -- inferred equivalent call
end

function EventFloors.NoteStagedGrant(self, p)
	if not EventFloors.IsStaged(self) then
		return
	end
	if type(self.DevGranted) ~= "table" then
		self.DevGranted = {}
	end
	self.DevGranted[key(p)] = true -- inferred equivalent call
end

function EventFloors.RestoreReal(self): boolean
	if not EventFloors.IsStaged(self) then
		return false
	end
	local devReal = type(self.DevReal) == "table" and self.DevReal or {}
	self.Floor = tonumber(devReal.Floor) or 1
	self.Progress = copyProgress(devReal.Progress)
	self.Claimed = if type(devReal.Claimed) == "table" then table.clone(devReal.Claimed) else {}
	self.DevStaged, self.DevReal = nil, nil
	return true
end

function EventFloors.ApplyPreset(self, p, preset): boolean
	if not table.find(EventFloors.PRESETS, preset) then
		return false
	end
	if not EventFloors.IsStaged(self) then
		self.DevReal = {
			Floor = self.Floor,
			Progress = copyProgress(self.Progress),
			Claimed = if type(self.Claimed) == "table" then table.clone(self.Claimed) else {},
		}
		self.DevStaged = true
	end
	local len = #p.Floors
	local function claimThrough(count2)
		self.Floor = count2 + 1
		self.Progress, self.Claimed = {}, {}
		for i = 1, count2 do
			self.Claimed[key(i)] = true -- inferred equivalent call
			local byId = {}
			for _, challenge in ipairs(p.Floors[i].Challenges) do
				byId[challenge.Id] = challenge.Required
			end
			self.Progress[key(i)] = byId -- inferred equivalent call
		end
	end

	local function fill(key2, p2: number)
		local byId = {}
		for i, challenge in ipairs(p.Floors[key2].Challenges) do
			if i <= p2 then
				byId[challenge.Id] = challenge.Required
			elseif i == p2 + 1 and challenge.Required > 1 then
				byId[challenge.Id] = math.floor(challenge.Required * 0.7)
			end
		end
		self.Progress[key(key2)] = byId -- inferred equivalent call
	end
	if preset == "fresh" then
		self.Floor = 1
		self.Progress, self.Claimed = {}, {}
	elseif preset == "mid" then
		claimThrough(5)
		fill(6, 2)
	elseif preset == "ready" then
		claimThrough(5)
		fill(6, #p.Floors[6].Challenges)
	elseif preset == "boss" then
		claimThrough(len - 1)
		fill(len, 3)
	elseif preset == "bossready" then
		claimThrough(len - 1)
		fill(len, #p.Floors[len].Challenges)
	elseif preset == "review" then
		claimThrough(3)
	elseif preset == "done" then
		claimThrough(len)
	else
		return false
	end
	return true
end

return EventFloors