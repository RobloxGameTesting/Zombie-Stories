local function kill(id, class, p, required) -- 46 equivalent calls inferred from this helper
	return {
		Id = id,
		Text = string.format("Kill %d %s", required, p),
		Event = "TowerKill",
		Class = class,
		Required = required,
		Scope = "Tower",
	}
end

local function boss(id, class, p, required)
	return {
		Id = id,
		Text = if required == 1
			then string.format("Defeat the %s", p)
			else string.format("Defeat the %s %d times", p, required),
		Event = "TowerBossKill",
		Class = class,
		Required = required,
		Scope = "Tower",
	}
end

local function reach(id, floor) -- 7 equivalent calls inferred from this helper
	return {
		Id = id,
		Text = string.format("Reach Zombie Tower floor %d", floor),
		Event = "TowerFloorReached",
		Floor = floor,
		Required = 1,
		Scope = "Tower",
	}
end

local function clear(id, required) -- 3 equivalent calls inferred from this helper
	local text = required == 1 and "Clear Zombie Tower" or string.format("Clear Zombie Tower %d times", required)
	return {
		Id = id,
		Text = text,
		Event = "TowerCleared",
		Required = required,
		Scope = "Tower",
	}
end

local function story(id, required) -- 3 equivalent calls inferred from this helper
	return {
		Id = id,
		Text = required == 1 and "Finish a story chapter on Medium or higher"
			or string.format("Finish %d story chapters on Medium or higher", required),
		Event = "StoryEnded",
		MinDifficulty = 2,
		Required = required,
		Scope = "AnyStory",
	}
end

local function item(itemId) -- 13 equivalent calls inferred from this helper
	return { Kind = "Item", ItemId = itemId }
end

local function zbucks(amount) -- 10 equivalent calls inferred from this helper
	return { Kind = "ZBucks", Amount = amount }
end

local THANKSGIVING2026 = {
	Id = "THANKSGIVING2026",
	DevLabel = "TG26",
	LiveSwitch = { DefaultEnabled = true },
	DataStoreKey = "THANKSGIVING2026",
	Title = "Thanksgiving",
	CurrencyName = "Turkey Coins",
	ClientKeys = {
		Pending = "TG26PendingCoins",
		RunTotal = "TG26RunCoins",
		DropToday = "TG26DropToday",
		DropCap = "TG26DropCap",
		RunCap = "TG26RunCap",
		Active = "TG26CoinsActive",
		Drop = "TG26CoinDrop",
		RunEnd = "TG26RunEnd",
	},
	Enabled = false,

	StartTimestamp = 1795024738,
	EndTimestamp = 1796428799,
	ActiveOrder = 3,
	DevDayStep = 1,
	SecondsPerDay = 86400,
	TestUniverseId = 1970013852,

	Floors = {
		{ Challenges = { kill("F1_CULTIST", "ZT_Cultist", "Cultists", 25) }, Rewards = { zbucks(250) } }, -- inferred equivalent call
		{ Challenges = { reach("F2_REACH", 3) }, Rewards = { item("1030") } }, -- inferred equivalent call
		{
			Challenges = { kill("F3_SKELETAL", "ZT_SkeletalCultist", "Skeletal Cultists", 30) }, -- inferred equivalent call
			Rewards = { zbucks(300) }, -- inferred equivalent call
		},
		{ Challenges = { reach("F4_REACH", 9) }, Rewards = { item("1047") } }, -- inferred equivalent call
		{ Challenges = { kill("F5_CULTIST", "ZT_Cultist", "Cultists", 50) }, Rewards = { zbucks(500) } }, -- inferred equivalent call
		{
			Challenges = {
				kill("F6_CULTIST", "ZT_Cultist", "Cultists", 120), -- inferred equivalent call
				kill("F6_SKELETAL", "ZT_SkeletalCultist", "Skeletal Cultists", 40), -- inferred equivalent call
				boss("F6_ENFORCER", "ZT_Enforcer", "Enforcer", 1),
				story("F6_STORY", 1), -- inferred equivalent call
			},
			Rewards = { item("1054") }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F7_CULTIST", "ZT_Cultist", "Cultists", 150), -- inferred equivalent call
				kill("F7_SOLDIER", "ZT_SoldierCultist", "Soldier Cultists", 50), -- inferred equivalent call
				kill("F7_LURKER", "ZT_Lurker", "Lurkers", 10), -- inferred equivalent call
				reach("F7_REACH", 12), -- inferred equivalent call
			},

			Rewards = { zbucks(750) }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F8_CULTIST", "ZT_Cultist", "Cultists", 180), -- inferred equivalent call
				kill("F8_FORTIFIED", "ZT_FortifiedCultist", "Fortified Cultists", 20), -- inferred equivalent call
				kill("F8_SPIRIT", "ZT_BloodSpirit", "Blood Spirits", 25), -- inferred equivalent call
				boss("F8_ENFORCER", "ZT_Enforcer", "Enforcer", 2),
			},
			Rewards = { item("1052") }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F9_CULTIST", "ZT_Cultist", "Cultists", 210), -- inferred equivalent call
				kill("F9_SOLDIER", "ZT_SoldierCultist", "Soldier Cultists", 65), -- inferred equivalent call
				boss("F9_ENFORCER", "ZT_Enforcer", "Enforcer", 1),
				reach("F9_REACH", 18), -- inferred equivalent call
				kill("F9_LURKER", "ZT_Lurker", "Lurkers", 20), -- inferred equivalent call
			},
			Rewards = { item("1045") }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F10_CULTIST", "ZT_Cultist", "Cultists", 240), -- inferred equivalent call
				kill("F10_SKELETAL", "ZT_SkeletalCultist", "Skeletal Cultists", 80), -- inferred equivalent call
				kill("F10_FORTIFIED", "ZT_FortifiedCultist", "Fortified Cultists", 30), -- inferred equivalent call
				story("F10_STORY", 2), -- inferred equivalent call
			},

			Rewards = { zbucks(1000) }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F11_CULTIST", "ZT_Cultist", "Cultists", 270), -- inferred equivalent call
				kill("F11_SPIRIT", "ZT_BloodSpirit", "Blood Spirits", 40), -- inferred equivalent call
				kill("F11_LURKER", "ZT_Lurker", "Lurkers", 25), -- inferred equivalent call
				reach("F11_REACH", 20), -- inferred equivalent call
			},

			Rewards = { item("1035") }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F12_CULTIST", "ZT_Cultist", "Cultists", 300), -- inferred equivalent call
				kill("F12_SOLDIER", "ZT_SoldierCultist", "Soldier Cultists", 100), -- inferred equivalent call
				boss("F12_ENFORCER", "ZT_Enforcer", "Enforcer", 3),
				kill("F12_FORTIFIED", "ZT_FortifiedCultist", "Fortified Cultists", 40), -- inferred equivalent call
				reach("F12_REACH", 22), -- inferred equivalent call
			},
			Rewards = { zbucks(1250) }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F13_CULTIST", "ZT_Cultist", "Cultists", 330), -- inferred equivalent call
				boss("F13_LOYAL", "ZT_LoyalCultist", "Loyal Cultist", 1),
				kill("F13_SPIRIT", "ZT_BloodSpirit", "Blood Spirits", 50), -- inferred equivalent call
				kill("F13_LURKER", "ZT_Lurker", "Lurkers", 30), -- inferred equivalent call
			},
			Rewards = { item("1075") }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F14_CULTIST", "ZT_Cultist", "Cultists", 360), -- inferred equivalent call
				kill("F14_SKELETAL", "ZT_SkeletalCultist", "Skeletal Cultists", 120), -- inferred equivalent call
				boss("F14_LOYAL", "ZT_LoyalCultist", "Loyal Cultist", 2),
				story("F14_STORY", 3), -- inferred equivalent call
			},
			Rewards = { zbucks(1500) }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F15_CULTIST", "ZT_Cultist", "Cultists", 390), -- inferred equivalent call
				kill("F15_SOLDIER", "ZT_SoldierCultist", "Soldier Cultists", 130), -- inferred equivalent call
				kill("F15_FORTIFIED", "ZT_FortifiedCultist", "Fortified Cultists", 50), -- inferred equivalent call
				boss("F15_LOYAL", "ZT_LoyalCultist", "Loyal Cultist", 2),
				reach("F15_REACH", 24), -- inferred equivalent call
			},
			Rewards = { item("1122") }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F16_CULTIST", "ZT_Cultist", "Cultists", 420), -- inferred equivalent call
				kill("F16_SPIRIT", "ZT_BloodSpirit", "Blood Spirits", 60), -- inferred equivalent call
				kill("F16_LURKER", "ZT_Lurker", "Lurkers", 35), -- inferred equivalent call
				clear("F16_CLEAR", 1), -- inferred equivalent call
			},

			Rewards = { zbucks(1750) }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F17_CULTIST", "ZT_Cultist", "Cultists", 450), -- inferred equivalent call
				kill("F17_SKELETAL", "ZT_SkeletalCultist", "Skeletal Cultists", 150), -- inferred equivalent call
				boss("F17_LOYAL", "ZT_LoyalCultist", "Loyal Cultist", 3),
				boss("F17_HIVE", "ZT_LivingHive", "Living Hive", 1),
			},
			Rewards = { item("1098") }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F18_CULTIST", "ZT_Cultist", "Cultists", 475), -- inferred equivalent call
				kill("F18_SOLDIER", "ZT_SoldierCultist", "Soldier Cultists", 160), -- inferred equivalent call
				kill("F18_FORTIFIED", "ZT_FortifiedCultist", "Fortified Cultists", 60), -- inferred equivalent call
				boss("F18_ENFORCER", "ZT_Enforcer", "Enforcer", 4),
				kill("F18_SPIRIT", "ZT_BloodSpirit", "Blood Spirits", 80), -- inferred equivalent call
			},
			Rewards = { zbucks(2000) }, -- inferred equivalent call
		},
		{
			Challenges = {
				kill("F19_CULTIST", "ZT_Cultist", "Cultists", 500), -- inferred equivalent call
				kill("F19_LURKER", "ZT_Lurker", "Lurkers", 40), -- inferred equivalent call
				boss("F19_LOYAL", "ZT_LoyalCultist", "Loyal Cultist", 4),
				clear("F19_CLEAR", 2), -- inferred equivalent call
			},
			Rewards = { item("1025") }, -- inferred equivalent call
		},
		{
			Boss = true,
			Challenges = {
				boss("F20_HIVE", "ZT_LivingHive", "Living Hive", 1),
				clear("F20_CLEAR", 3), -- inferred equivalent call
				boss("F20_ENFORCER", "ZT_Enforcer", "Enforcer", 5),
				boss("F20_LOYAL", "ZT_LoyalCultist", "Loyal Cultist", 5),
				kill("F20_CULTIST", "ZT_Cultist", "Cultists", 750), -- inferred equivalent call
				kill("F20_FORTIFIED", "ZT_FortifiedCultist", "Fortified Cultists", 60), -- inferred equivalent call
				kill("F20_LURKER", "ZT_Lurker", "Lurkers", 40), -- inferred equivalent call
				kill("F20_SPIRIT", "ZT_BloodSpirit", "Blood Spirits", 100), -- inferred equivalent call
			},
			Rewards = { item("1095"), item("1099"), zbucks(2500), item("1097") }, -- inferred equivalent call
		},
	},
	Drops = {
		Chance = 1,
		Amount = 10,
		HostAmount = 5,
		DailyCap = 5000,
		RunCap = 400,
		FriendChanceMultiplier = 1,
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
		Chance = 1,
		Amount = 10,
		RunCap = 900,
		Multiplier = 1,
	},
	WaveBonus = { Base = 0, PerWave = 0, Maximum = 0, FriendMultiplier = 1, BankEveryWaves = 5 },
	Milestones = { Amounts = {}, RepeatAfterWave = math.huge, RepeatEveryWaves = 1, RepeatAmount = 0 },
	ClearBonus = {
		Amount = 0,
		FullWinsPerChapter = 1,
		RepeatAmount = 0,
		DailyCap = 0,
		MinRunSeconds = 0,
		ChapterOverrides = {},
	},
	TowerContext = "ZTWR:1",

	SharedKillClasses = { ZT_Enforcer = true, ZT_LoyalCultist = true, ZT_LivingHive = true },
	RateLimitSeconds = 1,
	Text = { Closed = "The Thanksgiving event has ended." },

	DevOverrides = {
		StudioAutoStage = false,
		StudioPreset = "mid",
	},

	Art = {
		Header = nil,
		Row = nil,
		BossRow = nil,
		Banner = nil,
		BossBanner = nil,
		Card = nil,
	},

	FeaturedBundleId = nil,
	Shop = {
		Items = {
			{ Id = "TG26_R1", Currency = "Robux", BundleId = "TG26_ROBUX_ITEM_1" },
			{ Id = "TG26_R2", Currency = "Robux", BundleId = "TG26_ROBUX_ITEM_2" },
			{ Id = "TG26_R3", Currency = "Robux", BundleId = "TG26_ROBUX_BUNDLE_1" },
			{ Id = "TG26_Z1", Currency = "ZBucks", ItemId = "1113", Price = 6000 },
			{ Id = "TG26_Z2", Currency = "ZBucks", ItemId = "1114", Price = 6000 },
			{ Id = "TG26_Z3", Currency = "ZBucks", ItemId = "1119", Price = 9000 },
			{ Id = "TG26_Z4", Currency = "ZBucks", ItemId = "1122", Price = 12000 },
		},

		Text = { Closed = "The Thanksgiving shop is closed." },
		Analytics = { ShopBuy = "TG26ShopBuy" },
		RateLimitSeconds = 1,

		Slots = {
			{ Slot = 1, ItemId = "3110", Currency = "Turkey Coins", Price = 2500 },
			{ Slot = 2, ItemId = "2155", Currency = "Turkey Coins", Price = 3250 },
			{ Slot = 3, ItemId = "1329", Currency = "Turkey Coins", Price = 2500 },
			{ Slot = 4, ItemId = "1328", Currency = "Turkey Coins", Price = 2000 },
			{ Slot = 5, ItemId = "3109", Currency = "Turkey Coins", Price = 2500 },
			{ Slot = 6, ItemId = "1327", Currency = "Turkey Coins", Price = 2000 },
			{ Slot = 7, ItemId = "2154", Currency = "Turkey Coins", Price = 1250 },
			{ Slot = 8, ItemId = "3111", Currency = "Turkey Coins", Price = 1750 },
		},
	},

	PumpkinRank = { DisplayName = "Rank", Costs = {}, Discounts = {}, PriceRounding = 10, RankRewards = {} },
	Badges = {},
	Conversion = {
		CandyPerZBuck = 10,
		MaxZBucks = 1500,
	},

	Rewards = {
		{
			RewardId = "TG26_MILESTONE_25",
			Title = "Licensed to Hunt",
			Event = "TurkeyKill",
			RequiredCount = 25,
			RewardType = "ZBucks",
			RewardAmount = 250,
			RewardCrates = { { CrateId = "Primary", Amount = 1 } },
			GoalText = "LICENSED TO HUNT: KILL 25 TURKEYS",
			TrailStep = true,
		},
		{
			RewardId = "TG26_MILESTONE_150",
			Title = "Certified Turkey Hunter",
			Event = "TurkeyKill",
			RequiredCount = 150,
			RewardType = "ZBucks",
			RewardAmount = 250,
			RewardCrates = {
				{ CrateId = "Primary", Amount = 1 },
				{ CrateId = "Secondary", Amount = 1 },
				{ CrateId = "Melee", Amount = 1 },
			},
			GoalText = "CERTIFIED TURKEY HUNTER: KILL 150 TURKEYS",
			TrailStep = true,
		},
		{
			RewardId = "TG26_MILESTONE_500",
			Title = "Calamity of Turkeykind",
			Event = "TurkeyKill",
			RequiredCount = 500,
			RewardType = "ZBucks",
			RewardAmount = 1500,

			RewardCrates = {
				{ CrateId = "MythicalPrimary", Amount = 2 },
				{ CrateId = "MythicalSecondary", Amount = 1 },
				{ CrateId = "MythicalMelee", Amount = 1 },
			},
			GoalText = "CALAMITY OF TURKEYKIND: KILL 500 TURKEYS",
			TrailStep = true,
		},
	},

	GoalScopes = {
		StoryEnded = "AnyStory",
		TurkeyKill = "AnyStory",
		TurkeyGrappleEscape = "AnyStory",
	},

	DailyGoals = {
		{
			GoalId = "TG26_DAILY_STORY_1",
			Title = "Story Time",
			Event = "StoryEnded",
			RequiredCount = 1,
			RewardType = "Turkey Coins",
			RewardAmount = 350,
			GoalText = "COMPLETE 1 STORY",
		},
		{
			GoalId = "TG26_DAILY_TURKEYS_10",
			Title = "Turkey Hunter",
			Event = "TurkeyKill",
			RequiredCount = 10,
			RewardType = "Turkey Coins",
			RewardAmount = 250,
			GoalText = "KILL 10 TURKEYS",
		},
		{
			GoalId = "TG26_DAILY_ESCAPE_1",
			Title = "Break Free",
			Event = "TurkeyGrappleEscape",
			RequiredCount = 1,
			RewardType = "Turkey Coins",
			RewardAmount = 75,
			GoalText = "ESCAPE A TURKEY GRAPPLE",
		},
	},

	Window = {
		Tabs = { { "Shop", "SHOP" }, { "Challenges", "CHALLENGES" } },
		TrailTitle = "TURKEY MILESTONES",
		CurrencyIcon = "rbxassetid://128478358564858",
		CardImage = "rbxassetid://95984262256654",
		NotifyHeader = "Turkey Coins",

		Palette = {
			Panel = { 42, 32, 26 },
			PanelInset = { 24, 18, 14 },
			HeaderBand = { 56, 40, 28 },
			HeaderLine = { 214, 170, 82 },
			Border = { 104, 80, 58 },
			Accent = { 232, 182, 84 },
			Secondary = { 138, 170, 96 },
			SecondaryText = { 214, 232, 190 },
			HeaderText = { 250, 240, 222 },
			Muted = { 214, 200, 180 },
			TabBorder = { 168, 140, 110 },
			CandyStroke = { 232, 182, 84 },
			ScrollThumb = { 150, 120, 90 },
			ButtonGradient = { { 92, 66, 44 }, { 34, 24, 16 } },
			SelectedTabFill = { { 122, 84, 30 }, { 60, 40, 14 } },
			CandyButtonGradient = { { 150, 98, 30 }, { 70, 46, 20 } },
		},
	},

	GetDiscountPercent = function(self, value)
		local maxDiscount = 0
		for i, discount in pairs(self.PumpkinRank.Discounts) do
			if i <= (tonumber(value) or 0) and discount > maxDiscount then
				maxDiscount = discount
			end
		end
		return maxDiscount
	end,

	GetShopPrice = function(self, value, p)
		if type(value) ~= "number" then
			return nil
		end
		local pumpkinRank = self.PumpkinRank
		local remaining = 1 - self:GetDiscountPercent(p) / 100
		return math.floor(value * remaining / pumpkinRank.PriceRounding + 0.5) * pumpkinRank.PriceRounding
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
THANKSGIVING2026.ActiveFrom = THANKSGIVING2026.StartTimestamp
THANKSGIVING2026.ActiveUntil = THANKSGIVING2026.EndTimestamp
return THANKSGIVING2026