local SkillTypes = require("./SkillTypes")

return {
	{
		id = "steadyAim",
		name = "Steady Aim",
		branch = "Combat",
		tier = 1,
		maxRank = 5,
		costs = {
			{ type = "SP", amount = 1 },
			{ type = "ZBucks", amount = 250 },
		},
		description = "-4% recoil per rank",
		modifiers = { { stat = "RecoilMult", perRank = -0.04 } },
		effectPerRank = 4,
		requirements = {
			logic = "all",
			requirements = {
				{ type = "skill", skillId = "core3", minRank = 1 },
			},
		},
	}, {
		id = "fastHands",
		name = "Fast Hands",
		branch = "Combat",
		tier = 1,
		maxRank = 5,
		costs = {
			{ type = "SP", amount = 1 },
			{ type = "ZBucks", amount = 250 },
		},
		description = "+4% reload speed per rank",
		modifiers = { { stat = "ReloadSpeedMult", perRank = 0.04 } },
		effectPerRank = 4,
		requirements = {
			logic = "all",
			requirements = {
				{ type = "skill", skillId = "core3", minRank = 1 },
			},
		},
	}, {
		id = "deepPockets",
		name = "Deep Pockets",
		branch = "Combat",
		tier = 2,
		maxRank = 5,
		costs = {
			{ type = "SP", amount = 2 },
			{ type = "ZBucks", amount = 500 },
		},
		description = "+8% ammo capacity per rank",
		modifiers = { { stat = "AmmoCapacityMult", perRank = 0.08 } },
		effectPerRank = 8,
		requirements = {
			logic = "any",
			requirements = {
				{ type = "skill", skillId = "steadyAim", minRank = 1 },
				{ type = "skill", skillId = "fastHands", minRank = 1 },
			},
		},
	}, {
		id = "quickInteract",
		name = "Quick Interact",
		branch = "Combat",
		tier = 2,
		maxRank = 3,
		costs = {
			{ type = "SP", amount = 2 },
			{ type = "ZBucks", amount = 500 },
		},
		description = "+5% interact speed per rank",
		modifiers = { { stat = "InteractSpeedMult", perRank = 0.05 } },
		effectPerRank = 5,
		requirements = {
			logic = "any",
			requirements = {
				{ type = "skill", skillId = "steadyAim", minRank = 1 },
				{ type = "skill", skillId = "fastHands", minRank = 1 },
			},
		},
	}, {
		id = "sleightSwitch",
		name = "Sleight Switch",
		branch = "Combat",
		tier = 2,
		maxRank = 3,
		costs = {
			{ type = "SP", amount = 2 },
			{ type = "ZBucks", amount = 500 },
		},
		description = "+10% swap speed per rank",
		modifiers = { { stat = "SwapSpeedMult", perRank = 0.1 } },
		effectPerRank = 10,
		requirements = {
			logic = "any",
			requirements = {
				{ type = "skill", skillId = "steadyAim", minRank = 1 },
				{ type = "skill", skillId = "fastHands", minRank = 1 },
			},
		},
	}, {
		id = "meleeTempo",
		name = "Melee Tempo",
		branch = "Combat",
		tier = 2,
		maxRank = 3,
		costs = {
			{ type = "SP", amount = 2 },
			{ type = "ZBucks", amount = 500 },
		},
		description = "+10% melee swing speed per rank",
		modifiers = { { stat = "MeleeSwingSpeedMult", perRank = 0.1 } },
		effectPerRank = 10,
		requirements = {
			logic = "any",
			requirements = {
				{ type = "skill", skillId = "steadyAim", minRank = 1 },
				{ type = "skill", skillId = "fastHands", minRank = 1 },
			},
		},
	}, {
		id = "fury",
		name = "Fury",
		branch = "Combat",
		tier = 3,
		maxRank = 1,
		costs = {
			{ type = "SP", amount = 3 },
			{ type = "ZBucks", amount = 1000 },
			{ type = "Gems", amount = 35 },
		},
		description = "Below 25% HP, +25% damage",
		modifiers = { { stat = "DamageDealtMult", perRank = 0.25, when = "LowHealth" } },
		requirements = {
			logic = "all",
			requirements = {
				{ type = "tier", branch = "Combat", tier = 2, count = 4 },
			},
		},
	},

	{
		id = "deadEye",
		name = "Dead Eye",
		branch = "Combat",
		tier = 3,
		maxRank = 1,
		costs = {
			{ type = "SP", amount = 3 },
			{ type = "ZBucks", amount = 1000 },
			{ type = "Gems", amount = 35 },
		},
		description = "+10% damage when stationary for 1 second",
		modifiers = { { stat = "DamageDealtMult", perRank = 0.1, when = "Stationary" } },
		requirements = {
			logic = "all",
			requirements = {
				{ type = "tier", branch = "Combat", tier = 2, count = 4 },
			},
		},
	},

	{
		id = "parryMaster",
		name = "Parry Master",
		branch = "Combat",
		tier = 3,
		maxRank = 3,
		costs = {
			{ type = "SP", amount = 3 },
			{ type = "ZBucks", amount = 1000 },
			{ type = "Gems", amount = 35 },
		},
		firstRankOnlyCosts = { "Gems" },
		description = "+0.1s parry window per rank",
		modifiers = { { stat = "ParryWindowBonus", perRank = 0.1 } },
		effectPerRank = 0.1,
		requirements = {
			logic = "all",
			requirements = {
				{ type = "tier", branch = "Combat", tier = 2, count = 4 },
			},
		},
	}, {
		id = "quickDraw",
		name = "Quick Draw",
		branch = "Combat",
		tier = 4,
		maxRank = 1,
		costs = {
			{ type = "SP", amount = 3 },
			{ type = "ZBucks", amount = 2000 },
			{ type = "Gems", amount = 100 },
		},
		description = "Primary lowers to side, pull pistol one-handed, shoot immediately",
		requirements = {
			logic = "all",
			requirements = {
				{ type = "tier", branch = "Combat", tier = 3, count = 3 },
			},
		},
	},
}