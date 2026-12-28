local HALLOWEEN2026 = {
	Id = "HALLOWEEN2026",
	DevLabel = "HW26",
	LiveSwitch = {
		EnabledKey = "zs_hw26_enabled",
		ForceKey = "zs_hw26_testing_force_active",
		ForceAttribute = "HW26ConfiguredForce",
		DefaultEnabled = true,
	},
	DataStoreKey = "HALLOWEEN2026",
	Title = "Halloween 2026",
	CurrencyName = "Candy",
	ClientKeys = {
		Pending = "HW26PendingCandy",
		RunTotal = "HW26RunCandy",
		DropToday = "HW26DropToday",
		DropCap = "HW26DropCap",
		Active = "HW26CandyActive",
		Drop = "HW26CandyDrop",
		RunEnd = "HW26RunEnd",
	},
	Enabled = true,
	InjectExampleDaily = true,
	StartTimestamp = 1792879200,
	EndTimestamp = 1795391999,
	ShopEndTimestamp = 1795651199,
	ActiveOrder = 2,
	DevDayStep = 1,
	SecondsPerDay = 86400,
	TestUniverseId = 1970013852,
	Drops = {
		Chance = 0.25,
		Amount = 4,
		DailyCap = 10000,
		FriendChanceMultiplier = 1.1,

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
	NoMercy = {
		StoryContext = "ZTWR:4",
		Chance = 0.2,
		Multiplier = 1,
		WaveTiers = {
			{ UntilWave = 5, Amount = 3 },
			{ UntilWave = 10, Amount = 4 },
			{ UntilWave = 15, Amount = 5 },
			{ UntilWave = 20, Amount = 6 },
			{
				UntilWave = math.huge,
				Amount = 7,
			},
		},
	},

	GoalScopes = {
		CandyEarned = "AnyStory",
		StoryEnded = "AnyStory",
		NoMercyKill = "NoMercy",
		MiniBossKill = "NoMercy",
		RoundsSurvived = "NoMercy",
		TerrorRoundSurvived = "NoMercy",
	},

	WaveBonus = {
		Base = 5,
		PerWave = 2,
		Maximum = 50,
		FriendMultiplier = 1.1,
		BankEveryWaves = 5,
	},
	Milestones = {
		Amounts = { [5] = 25, [10] = 50, [15] = 100, [20] = 150, [25] = 200, [30] = 250 },
		RepeatAfterWave = 30,
		RepeatEveryWaves = 5,
		RepeatAmount = 250,
	},
	ClearBonus = {
		Amount = 225,
		FullWinsPerChapter = 2,
		RepeatAmount = 50,
		DailyCap = 1800,
		MinRunSeconds = 300,
		ChapterOverrides = { ["ZTWR:4"] = 0 },
	},
	Shop = {
		Text = { Closed = "The Halloween candy shop is closed." },
		Analytics = { ShopBuy = "HW26ShopBuy", RankUp = "PumpkinRankUp", RankSKU = "PumpkinRank" },
		RateLimitSeconds = 1,

		Slots = {
			{ Slot = 1, ItemId = "2161", Currency = "Candy", Price = 3000 },
			{ Slot = 2, ItemId = "1349", Currency = "Candy", Price = 6000 },
			{ Slot = 3, ItemId = "2162", Currency = "Candy", Price = 6000 },
			{ Slot = 4, ItemId = "1350", Currency = "Candy", Price = 6000 },
			{ Slot = 5, ItemId = "1351", Currency = "ZBucks", Price = 6000 },
		},
	},

	FeaturedBundleId = "SINISTER_M200_BUNDLE",
	PumpkinRank = {
		DisplayName = "Eclipse Rank",
		Costs = { 1000, 1500, 2000, 2000, 2500, 3000, 3000, 3500, 4000, 5500 },

		Discounts = { [2] = 15, [5] = 25 },
		PriceRounding = 10,

		RankRewards = {
			[1] = { ZBucks = 250 },
			[3] = { Crates = { { CrateId = "Primary", Amount = 1 } }, ZBucks = 750 },
			[4] = { Crates = { { CrateId = "Primary", Amount = 3 } }, ZBucks = 1250 },
			[5] = { Crates = { { CrateId = "MythicalPrimary", Amount = 1 } } },
			[6] = { CharmItemId = "C9", ZBucks = 1750 },
			[7] = { Crates = { { CrateId = "MythicalPrimary", Amount = 1 }, { CrateId = "Primary", Amount = 5 } } },
			[8] = { CharmItemId = "C10", ZBucks = 1750 },
			[9] = {
				Crates = { { CrateId = "MythicalPrimary", Amount = 3 }, { CrateId = "MythicalMelee", Amount = 1 } },
			},
			[10] = { CharmItemId = "C11", ZBucks = 3250 },
		},
		ExclusiveOutfitName = "Metalpiercer",
		ExclusiveOutfitItemId = "4040",
	},
	Badges = {
		{ Threshold = 50000, BadgeId = 0 },
		{ Threshold = 75000, BadgeId = 0 },
		{ Threshold = 180_000, BadgeId = 0 },
	},
	Conversion = {
		CandyPerZBuck = 10,
		MaxZBucks = 2000,
	},
	Bundle = { Enabled = true },
	Challenges = {
		Daily = { Goal = 100, Candy = 75 },
	},
	NoMercyHuntPool = {
		{ Type = "VampireSlasher", DisplayName = "Vampire Slasher", Plural = "Vampire Slashers", Count = 30 },
		{ Type = "ClownSlasher", DisplayName = "Clown Slasher", Plural = "Clown Slashers", Count = 30 },
		{ Type = "PumpkinCharger", DisplayName = "Pumpkin Charger", Plural = "Pumpkin Chargers", Count = 30 },
		{ Type = "ReaperSmasher", DisplayName = "Reaper Smasher", Plural = "Reaper Smashers", Count = 5 },
		{ Type = "FlyingBeamer", DisplayName = "Flying Beamer", Plural = "Flying Beamers", Count = 15 },
		{
			Type = "MadScientistCharger",
			DisplayName = "Mad Scientist Charger",
			Plural = "Mad Scientist Chargers",
			Count = 20,
		},
		{ Type = "WanderingSpirit", DisplayName = "Wandering Spirit", Plural = "Wandering Spirits", Count = 20 },
		{ Type = "PosessedSlasher", DisplayName = "Posessed Slasher", Plural = "Posessed Slashers", Count = 15 },
		{ Type = "RobotBeamer", DisplayName = "Robot Beamer", Plural = "Robot Beamers", Count = 8 },
	},
	LegacyChallengeIds = {
		HW26_TRAIL_KILLS_100 = "HW26_TRAIL_CURSED_ONE",
		PH_HW26_TRAIL_KILLS_100 = "HW26_TRAIL_CURSED_ONE",
		HW26_TRAIL_CLEARS_3 = "HW26_TRAIL_SURVIVE_10",
		PH_HW26_TRAIL_CLEARS_3 = "HW26_TRAIL_SURVIVE_10",
		HW26_TRAIL_KILLS_250 = "HW26_TRAIL_VAMPIRE_SLASHER",
		PH_HW26_TRAIL_KILLS_250 = "HW26_TRAIL_VAMPIRE_SLASHER",
		HW26_TRAIL_CLEARS_5 = "HW26_TRAIL_FLYING_BEAMER",
		PH_HW26_TRAIL_CLEARS_5 = "HW26_TRAIL_FLYING_BEAMER",
		HW26_TRAIL_KILLS_500 = "HW26_TRAIL_TRICKSTER",
		PH_HW26_TRAIL_KILLS_500 = "HW26_TRAIL_TRICKSTER",
		HW26_TRAIL_CLEARS_10 = "HW26_TRAIL_WEREBEAST",
		PH_HW26_TRAIL_CLEARS_10 = "HW26_TRAIL_WEREBEAST",
		HW26_DAILY_KILLS_100 = "HW26_DAILY_HUNTER",
		PH_HW26_DAILY_KILLS_100 = "HW26_DAILY_HUNTER",
		HW26_DAILY_CLEARS_1 = "HW26_DAILY_CANDY_100",
		PH_HW26_DAILY_CLEARS_1 = "HW26_DAILY_CANDY_100",
		HW26_DAILY_KILLS_200 = "HW26_DAILY_BOSS",
		PH_HW26_DAILY_KILLS_200 = "HW26_DAILY_BOSS",
		HW26_DAILY_CLEARS_2 = "HW26_DAILY_STORY_1",
		PH_HW26_DAILY_CLEARS_2 = "HW26_DAILY_STORY_1",
		PH_HW26_TRAIL_KILLS = "HW26_TRAIL_CURSED_ONE",
		PH_HW26_TRAIL_CLEARS = "HW26_TRAIL_SURVIVE_10",
	},
	LegacyRequiredCounts = {
		HW26_TRAIL_KILLS_100 = 100,
		PH_HW26_TRAIL_KILLS_100 = 100,
		HW26_TRAIL_CLEARS_3 = 3,
		PH_HW26_TRAIL_CLEARS_3 = 3,
		HW26_TRAIL_KILLS_250 = 250,
		PH_HW26_TRAIL_KILLS_250 = 250,
		HW26_TRAIL_CLEARS_5 = 5,
		PH_HW26_TRAIL_CLEARS_5 = 5,
		HW26_TRAIL_KILLS_500 = 500,
		PH_HW26_TRAIL_KILLS_500 = 500,
		HW26_TRAIL_CLEARS_10 = 10,
		PH_HW26_TRAIL_CLEARS_10 = 10,
		HW26_DAILY_KILLS_100 = 100,
		PH_HW26_DAILY_KILLS_100 = 100,
		HW26_DAILY_CLEARS_1 = 1,
		PH_HW26_DAILY_CLEARS_1 = 1,
		HW26_DAILY_KILLS_200 = 200,
		PH_HW26_DAILY_KILLS_200 = 200,
		HW26_DAILY_CLEARS_2 = 2,
		PH_HW26_DAILY_CLEARS_2 = 2,
		PH_HW26_TRAIL_KILLS = 100,
		PH_HW26_TRAIL_CLEARS = 3,
	},
	LegacyResetClaim = { PH_HW26_TRAIL_CLEARS_10 = true },
	Rewards = {
		{
			RewardId = "HW26_TRAIL_CANDY_500",
			Title = "Sweet Tooth",
			Event = "CandyEarned",
			RequiredCount = 500,
			RewardType = "Candy",
			RewardAmount = 50,
			GoalText = "COLLECT 500 CANDY",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_SURVIVE_10",
			Title = "Night Watch",
			Event = "RoundsSurvived",
			RequiredCount = 10,
			RewardType = "Candy",
			RewardAmount = 150,
			GoalText = "SURVIVE 10 ROUNDS IN ONE RUN",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_FLYING_BEAMER",
			Title = "Clip Their Wings",
			Event = "NoMercyKill",
			RequiredCount = 100,
			RewardType = "ZBucks",
			RewardAmount = 2500,
			ZombieType = "FlyingBeamer",
			GoalText = "KILL 100 FLYING BEAMERS",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_VAMPIRE_SLASHER",
			Title = "Stake Out",
			Event = "NoMercyKill",
			RequiredCount = 150,
			RewardType = "Candy",
			RewardAmount = 250,
			ZombieType = "VampireSlasher",
			GoalText = "KILL 150 VAMPIRE SLASHERS",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_CANDY_1000",
			Title = "Sugar Rush",
			Event = "CandyEarned",
			RequiredCount = 1000,
			RewardType = "Candy",
			RewardAmount = 100,
			GoalText = "COLLECT 1,000 CANDY",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_REAPER_SMASHER",
			Title = "Grim Work",
			Event = "NoMercyKill",
			RequiredCount = 20,
			RewardType = "ZBucks",
			RewardAmount = 2500,
			ZombieType = "ReaperSmasher",
			GoalText = "KILL 20 REAPER SMASHERS",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_TRICKSTER",
			Title = "No Tricks",
			Event = "MiniBossKill",
			RequiredCount = 1,
			RewardType = "Item",
			RewardItemId = "1347",
			BossType = "TheTrickster",
			GoalText = "DEFEAT THE TRICKSTER",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_WEREBEAST",
			Title = "Full Moon",
			Event = "MiniBossKill",
			RequiredCount = 1,
			RewardType = "Item",
			RewardItemId = "1348",
			BossType = "Werebeast",
			GoalText = "DEFEAT WEREBEAST",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_CURSED_ONE",
			Title = "Lift the Curse",
			Event = "MiniBossKill",
			RequiredCount = 1,
			RewardType = "Item",
			RewardItemId = "3119",
			BossType = "CursedOne",
			GoalText = "DEFEAT CURSED ONE",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_SURVIVE_20",
			Title = "Long Night",
			Event = "RoundsSurvived",
			RequiredCount = 20,
			RewardType = "Candy",
			RewardAmount = 250,
			GoalText = "SURVIVE 20 ROUNDS IN ONE RUN",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_CHIMERA_SMASHER",
			Title = "Beast Breaker",
			Event = "NoMercyKill",
			RequiredCount = 10,
			RewardType = "ZBucks",
			RewardAmount = 2500,
			ZombieType = "ChimeraSmasher",
			GoalText = "KILL 10 CHIMERA SMASHERS",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_SURVIVE_30",
			Title = "No Mercy",
			Event = "RoundsSurvived",
			RequiredCount = 30,
			RewardType = "Candy",
			RewardAmount = 250,
			GoalText = "SURVIVE 30 ROUNDS IN ONE RUN",
			TrailStep = true,
		},
		{
			RewardId = "HW26_TRAIL_VETERAN",
			Title = "Orochi",
			Event = "TerrorRoundSurvived",
			Difficulty = "Hard",
			RequiredCount = 5,
			RewardType = "Item",
			RewardItemId = "3122",
			GoalText = "SURVIVE 5 TERROR ROUNDS OF NO MERCY ON HARD",
			TrailStep = true,
		},
	},
	DailyGoals = {
		{
			GoalId = "HW26_DAILY_CANDY_100",
			Title = "Trick or Treat",
			Event = "CandyEarned",
			RequiredCount = 100,
			RewardType = "Candy",
			RewardAmount = 50,
			GoalText = "COLLECT 100 CANDY",
		},
		{
			GoalId = "HW26_DAILY_HUNTER",
			Title = "Hunter of the Day",
			Event = "NoMercyKill",
			RequiredCount = 30,
			RewardType = "Candy",
			RewardAmount = 75,
			DailyHunt = true,
		},
		{
			GoalId = "HW26_DAILY_STORY_1",
			Title = "Story Time",
			Event = "StoryEnded",
			RequiredCount = 1,
			RewardType = "Candy",
			RewardAmount = 150,
			GoalText = "COMPLETE 1 STORY",
		},
		{
			GoalId = "HW26_DAILY_BOSS",
			Title = "Boss Night",
			Event = "MiniBossKill",
			RequiredCount = 1,
			RewardType = "ZBucks",
			RewardAmount = 500,
			GoalText = "DEFEAT A MINI BOSS",
		},
	},

	GetDailyHunt = function(p, p2)
		return p.NoMercyHuntPool[(p2 * 7 + 3) % 9 + 1]
	end,

	GetQuestHunt = function(p, p2)
		local v = (p2 * 7 + 3) % 9 + 1
		return p.NoMercyHuntPool[(v + p2 * 5 % 8) % 9 + 1]
	end,

	GetShopPrice = function(self, value, p)
		if type(value) ~= "number" then
			return nil
		end
		local pumpkinRank = self.PumpkinRank
		local remaining = 1 - self:GetDiscountPercent(p) / 100
		return math.floor(value * remaining / pumpkinRank.PriceRounding + 0.5) * pumpkinRank.PriceRounding
	end,

	GetDiscountPercent = function(self, value)
		local maxDiscount = 0
		for i, discount in pairs(self.PumpkinRank.Discounts) do
			if i <= (tonumber(value) or 0) and discount > maxDiscount then
				maxDiscount = discount
			end
		end
		return maxDiscount
	end,

	GetBoughtCount = function(_, dict, key): number
		if type(dict) ~= "table" then
			return 0
		end
		local entry = dict[tostring(key)]
		if entry == nil then
			entry = dict[key]
		end
		if entry == true then
			return 1
		end
		return if type(entry) == "number" and entry == entry and entry > 0 then math.floor(entry) else 0
	end,
}
HALLOWEEN2026.ActiveFrom = HALLOWEEN2026.StartTimestamp
HALLOWEEN2026.ActiveUntil = HALLOWEEN2026.EndTimestamp

return HALLOWEEN2026