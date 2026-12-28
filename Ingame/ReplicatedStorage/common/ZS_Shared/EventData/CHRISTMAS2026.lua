local CHRISTMAS2026 = {
	Id = "CHRISTMAS2026",
	DataStoreKey = "CHRISTMAS2026",
	ClientSync = true,
	DevLabel = "XMAS26",
	Title = "Christmas 2026",
	CurrencyName = "Snowflakes",
	Enabled = true,
	LiveSwitch = { DefaultEnabled = true },
	ActiveOrder = 4,
	StartTimestamp = 1797976800,
	EndTimestamp = 1800741599,
	SecondsPerDay = 86400,
	TestUniverseId = 1970013852,
	Shop = {
		RateLimitSeconds = 1,
		Enabled = false,
		Bundles = { "XMAS26_SNOWDRIFT", "XMAS26_SLEIGHMASTER" },
		Slots = {
			{ Slot = 1, ItemId = "2059", Currency = "Snowflakes", Price = 1500 },
			{ Slot = 2, ItemId = "1059", Currency = "Snowflakes", Price = 2000 },
			{ Slot = 3, ItemId = "1126", Currency = "Snowflakes", Price = 2000 },
			{ Slot = 4, ItemId = "1099", Currency = "Snowflakes", Price = 3000 },
			{ Slot = 5, ItemId = "1270", Currency = "Snowflakes", Price = 3500 },
			{ Slot = 6, ItemId = "4004", Currency = "Snowflakes", Price = 4500 },
		},
	},
	EventRank = { Costs = {}, Discounts = {}, PriceRounding = 10, RankRewards = {} },
	Conversion = { CandyPerZBuck = 10, MaxZBucks = 2000 },
	ClientKeys = {
		Pending = "XMAS26PendingSnowflakes",
		RunTotal = "XMAS26RunSnowflakes",
		DropToday = "XMAS26DropToday",
		DropCap = "XMAS26DropCap",
		RunCap = "XMAS26RunCap",
		Active = "XMAS26SnowflakesActive",
		Drop = "XMAS26SnowflakeDrop",
		RunEnd = "XMAS26RunEnd",
	},
	Hud = {
		Glyph = "❄",
		Glow = { 139, 222, 255 },
		ReachCharacter = 103628757474085,
		CounterArrive = 85180744518221,
	},
	Drops = {
		Chance = 0.08,
		Amount = 3,
		DailyCap = math.huge,
		FriendChanceMultiplier = 1.1,

		Contexts = {
			["ZTWR:2"] = { ChanceMultiplier = 4, MaxSpawnRate = 1.5 },
			["EXT:4"] = { MaxSpawnRate = 1 },
		},
		Bosses = { ["ZTWR:2"] = { WINTERCALL = { Amount = 100, Lifetime = 120 } } },
		Modifiers = { Min = 0.1, Max = 1.25, SpawnRateWeight = 0.8 },
		Pickup = {
			Enabled = true,
			Radius = 10,
			ServerRadius = 12,
			Lifetime = 30,
			BlinkAt = 5,
			MaxPerPlayer = 120,
			CollectInterval = 0.1,
			FloorOffset = 1.5,
			FloorProbeDepth = 300,
			Spacing = 1.5,
		},
	},
	NoMercy = { StoryContext = "ZTWR:4" },
	WaveBonus = { Base = 0, PerWave = 0, Maximum = 0, FriendMultiplier = 1, BankEveryWaves = 5 },
	Milestones = { Amounts = {}, RepeatAfterWave = math.huge },
	ClearBonus = {
		ByDifficulty = { Easy = 40, Medium = 60, Hard = 80, Nightmare = 100 },
		DailyCap = math.huge,
		MinRunSeconds = 300,
		ChapterOverrides = { ["ZTWR:4"] = 0 },
	},
	DailyGoals = {
		{
			GoalId = "XMAS26_DAILY_KILLS_300",
			Event = "StoryKill",
			RequiredCount = 300,
			RewardType = "Snowflakes",
			RewardAmount = 150,
			GoalText = "KILL 300 ZOMBIES IN ANY CHAPTER",
		},
		{
			GoalId = "XMAS26_DAILY_CLEARS_2",
			Event = "StoryEnded",
			RequiredCount = 2,
			RewardType = "Snowflakes",
			RewardAmount = 200,
			GoalText = "FINISH 2 CHAPTERS",
		},
	},
	Rewards = {
		{
			RewardId = "XMAS26_WH_KILLS_1000",
			Event = "StoryKill",
			StoryContext = "ZTWR:2",
			RequiredCount = 1000,
			RewardType = "Snowflakes",
			RewardAmount = 400,
			GoalText = "KILL 1,000 ZOMBIES IN WILD HOLIDAY",
		},
		{
			RewardId = "XMAS26_WH_HARD",
			Event = "StoryEnded",
			StoryContext = "ZTWR:2",
			Difficulty = "Hard",
			RequiredCount = 1,
			RewardType = "Snowflakes",
			RewardAmount = 600,
			GoalText = "FINISH WILD HOLIDAY ON HARD",
		},
		{
			RewardId = "XMAS26_WH_HARD_3",
			Event = "StoryEnded",
			StoryContext = "ZTWR:2",
			Difficulty = "Hard",
			UnlockTimestamp = 1798588800,
			RequiredCount = 3,
			RewardType = "Snowflakes",
			RewardAmount = 1000,
			GoalText = "FINISH WILD HOLIDAY ON HARD 3 TIMES",
		},
		{
			RewardId = "XMAS26_WH_HARD_NO_DOWNS",
			Event = "StoryEnded",
			StoryContext = "ZTWR:2",
			Difficulty = "Hard",
			MaxDowns = 0,
			UnlockTimestamp = 1799193600,
			RequiredCount = 1,
			RewardType = "Snowflakes",
			RewardAmount = 1500,
			GoalText = "FINISH WILD HOLIDAY ON HARD WITH NO DOWNS",
		},
	},
	RewardPath = {
		Enabled = false,
		Hub = "D1",
		RateLimitSeconds = 0.5,
		RestrictedCrateZBucks = true,
		CrateByRarity = {
			Typical = "Primary",
			Mythical = "MythicalPrimary",
		},
	},
}
CHRISTMAS2026.ActiveFrom = CHRISTMAS2026.StartTimestamp
CHRISTMAS2026.ActiveUntil = CHRISTMAS2026.EndTimestamp

local function node(id, branch, step, kind, currency, cost, reward) -- 50 equivalent calls inferred from this helper
	return { Id = id, Branch = branch, Step = step, Kind = kind, Currency = currency, Cost = cost, Reward = reward }
end

CHRISTMAS2026.RewardPath.Nodes = {
	node("A17", "Sleigh Ride", 27, "item", "ZBucks", 400, { CharmItemId = "C21" }), -- inferred equivalent call
	node("A23", "Sleigh Ride", 29, "item", "Snowflakes", 2000, { ItemId = "4051" }), -- inferred equivalent call
	node("B8", "Sleigh Ride", 13, "crate", "ZBucks", 150, { CrateRarity = "Typical" }), -- inferred equivalent call
	node("B17", "Sleigh Ride", 26, "item", "ZBucks", 500, { CharmItemId = "C16" }), -- inferred equivalent call
	node("B18", "Sleigh Ride", 25, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("B19", "Sleigh Ride", 24, "gate", "Snowflakes", 500, { ItemId = "1354" }), -- inferred equivalent call
	node("B20", "Sleigh Ride", 25, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("B21", "Sleigh Ride", 26, "item", "ZBucks", 1250, { ItemId = "1365" }), -- inferred equivalent call
	node("B22", "Sleigh Ride", 27, "gate", "Snowflakes", 500, { ItemId = "1355" }), -- inferred equivalent call
	node("B23", "Sleigh Ride", 28, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("C8", "Sleigh Ride", 12, "gate", "Snowflakes", 150, { CharmItemId = "C14" }), -- inferred equivalent call
	node("C19", "Sleigh Ride", 23, "item", "ZBucks", 750, { ItemId = "1362" }), -- inferred equivalent call
	node("C23", "Sleigh Ride", 29, "item", "ZBucks", 1250, { CharmItemId = "C20" }), -- inferred equivalent call
	node("D2", "Golden Hour", 1, "crate", "ZBucks", 150, { CrateRarity = "Typical" }), -- inferred equivalent call
	node("D3", "Golden Hour", 2, "item", "ZBucks", 300, { ItemId = "1360" }), -- inferred equivalent call
	node("D4", "Golden Hour", 3, "gate", "Snowflakes", 150, { ItemId = "1359" }), -- inferred equivalent call
	node("D5", "Golden Hour", 4, "crate", "ZBucks", 150, { CrateRarity = "Typical" }), -- inferred equivalent call
	node("D7", "Golden Hour", 10, "crate", "ZBucks", 150, { CrateRarity = "Typical" }), -- inferred equivalent call
	node("D8", "Golden Hour", 11, "item", "ZBucks", 300, { CharmItemId = "C24" }), -- inferred equivalent call
	node("D9", "Golden Hour", 12, "gate", "Snowflakes", 150, { ItemId = "3123" }), -- inferred equivalent call
	node("D10", "Golden Hour", 13, "crate", "ZBucks", 150, { CrateRarity = "Typical" }), -- inferred equivalent call
	node("D11", "Golden Hour", 14, "item", "ZBucks", 500, { ItemId = "3124" }), -- inferred equivalent call
	node("D12", "Golden Hour", 15, "gate", "Snowflakes", 300, { CharmItemId = "C15" }), -- inferred equivalent call
	node("D13", "Golden Hour", 16, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("D14", "Golden Hour", 17, "item", "ZBucks", 500, { ItemId = "3125" }), -- inferred equivalent call
	node("D15", "Golden Hour", 18, "item", "ZBucks", 1750, { ItemId = "2170" }), -- inferred equivalent call
	node("D16", "Golden Hour", 19, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("D17", "Golden Hour", 20, "item", "ZBucks", 750, { ItemId = "1364" }), -- inferred equivalent call
	node("D18", "Golden Hour", 21, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("D19", "Golden Hour", 22, "item", "ZBucks", 400, { CharmItemId = "C22" }), -- inferred equivalent call
	node("D20", "Golden Hour", 23, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("D22", "Golden Hour", 31, "item", "Snowflakes", 2000, { ItemId = "1366" }), -- inferred equivalent call
	node("D23", "Golden Hour", 30, "gate", "Snowflakes", 750, { ItemId = "1361" }), -- inferred equivalent call
	node("D24", "Golden Hour", 31, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("D25", "Golden Hour", 32, "item", "Snowflakes", 2000, { ItemId = "4054" }), -- inferred equivalent call
	node("E4", "Rooftop Evac", 4, "item", "ZBucks", 300, { CharmItemId = "C13" }), -- inferred equivalent call
	node("E7", "Rooftop Evac", 9, "gate", "Snowflakes", 150, { ItemId = "2165" }), -- inferred equivalent call
	node("E20", "Rooftop Evac", 24, "item", "ZBucks", 400, { ItemId = "1363" }), -- inferred equivalent call
	node("E24", "Rooftop Evac", 30, "gate", "Snowflakes", 750, { ItemId = "1353" }), -- inferred equivalent call
	node("F4", "Rooftop Evac", 5, "crate", "ZBucks", 150, { CrateRarity = "Typical" }), -- inferred equivalent call
	node("F5", "Rooftop Evac", 6, "gate", "Snowflakes", 150, { ItemId = "1357" }), -- inferred equivalent call
	node("F6", "Rooftop Evac", 7, "item", "ZBucks", 300, { ItemId = "1358" }), -- inferred equivalent call
	node("F7", "Rooftop Evac", 8, "crate", "ZBucks", 150, { CrateRarity = "Typical" }), -- inferred equivalent call
	node("F20", "Rooftop Evac", 25, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("F21", "Rooftop Evac", 26, "item", "ZBucks", 500, { ItemId = "2164" }), -- inferred equivalent call
	node("F22", "Rooftop Evac", 27, "gate", "Snowflakes", 500, { CharmItemId = "C17" }), -- inferred equivalent call
	node("F23", "Rooftop Evac", 28, "crate", "ZBucks", 750, { CrateRarity = "Mythical" }), -- inferred equivalent call
	node("F24", "Rooftop Evac", 29, "item", "ZBucks", 1250, { ItemId = "4055" }), -- inferred equivalent call
	node("G5", "Rooftop Evac", 7, "item", "ZBucks", 300, { ItemId = "1356" }), -- inferred equivalent call
	node("G23", "Rooftop Evac", 29, "item", "Snowflakes", 2000, { ItemId = "4053" }), -- inferred equivalent call
}
local idSet = { [CHRISTMAS2026.RewardPath.Hub] = true }
for _, node2 in ipairs(CHRISTMAS2026.RewardPath.Nodes) do
	idSet[node2.Id] = true
end
for _, node2 in ipairs(CHRISTMAS2026.RewardPath.Nodes) do
	local byte = string.byte(node2.Id)
	local number = tonumber(string.sub(node2.Id, 2))
	node2.Requires = {}
	for _, Require in ipairs({
		string.char(byte - 1) .. number,
		string.char(byte + 1) .. number,
		string.char(byte) .. number - 1,
		string.char(byte) .. number + 1,
	}) do
		if idSet[Require] then
			table.insert(node2.Requires, Require)
		end
	end
end
return CHRISTMAS2026