local SkillTypes = require("./SkillTypes")

return {
	{
		id = "core1",
		name = "Basic Training",
		branch = "Core",
		tier = 1,
		maxRank = 1,
		costs = {
			{ type = "SP", amount = 1 },
			{ type = "ZBucks", amount = 100 },
		},
		description = "+5% skill point XP",
		modifiers = { { stat = "XPBonusMult", perRank = 0.05 } },
		effectPerRank = 5,
		requirements = nil,
	},

	{
		id = "core2",
		name = "Weight Lifting",
		branch = "Core",
		tier = 2,
		maxRank = 1,
		costs = {
			{ type = "SP", amount = 1 },
			{ type = "ZBucks", amount = 200 },
		},
		description = "+10% max HP",
		modifiers = { { stat = "MaxHPMult", perRank = 0.1 } },
		effectPerRank = 10,
		requirements = {
			logic = "all",
			requirements = {
				{ type = "skill", skillId = "core1", minRank = 1 },
			},
		},
	}, {
		id = "core3",
		name = "Combat Drills",
		branch = "Core",
		tier = 3,
		maxRank = 1,
		costs = {
			{ type = "SP", amount = 1 },
			{ type = "ZBucks", amount = 300 },
		},
		description = "+5% headshot damage",
		modifiers = {
			{ stat = "HeadshotDamageMult", perRank = 0.05 },
			{ stat = "DamageDealtMult", perRank = 0.05, when = "Headshot" },
		},
		effectPerRank = 5,
		requirements = {
			logic = "all",
			requirements = {
				{ type = "skill", skillId = "core2", minRank = 1 },
			},
		},
	}, {
		id = "core4",
		name = "Survival Drills",
		branch = "Core",
		tier = 4,
		maxRank = 1,
		costs = {
			{ type = "SP", amount = 1 },
			{ type = "ZBucks", amount = 400 },
		},
		description = "+1 down before spectator",
		modifiers = { { stat = "ExtraDowns", perRank = 1 } },
		effectPerRank = 1,
		requirements = {
			logic = "all",
			requirements = {
				{ type = "skill", skillId = "core3", minRank = 1 },
			},
		},
	}, {
		id = "core5",
		name = "Coming Soon",
		branch = "Core",
		tier = 5,
		maxRank = 1,
		costs = {
			{ type = "SP", amount = 1 },
			{ type = "ZBucks", amount = 500 },
		},
		description = "Coming soon",
		enabled = false,
		comingSoonText = "Unlocks with future update",
		requirements = {
			logic = "all",
			requirements = {
				{ type = "skill", skillId = "core4", minRank = 1 },
			},
		},
	},
}