local function createKillZombieQuest(options)
	return {
		Title = options.Title or "Kill %0d Zombies",
		Description = options.Description or "Shoot and kill zombies",
		Type = "KillZombie",

		TitleFormatKeys = { "Goal" },

		DescriptionFormatKeys = options.DescriptionFormatKeys,

		Props = options.Props,

		Goal = options.Range,
		Rewards = {
			ZBucks = {
				Amount = 0.5 * (options.RewardMultiplier or 1),
			},
		},
	}
end

local function createCompleteStoryQuest(options)
	local classXP
	if options.Props and options.Props.Class == "RandomClass" then
		classXP = {
			Type = "SelectedClass",
			Amount = 500 * (options.RewardMultiplier or 1),
		}
	end

	return {
		Title = options.Title or "Complete %0d Stories",
		TitleFormatKeys = options.TitleFormatKeys or { "Goal" },
		DescriptionFormatKeys = options.DescriptionFormatKeys,
		Description = options.Description or "Finish any story chapters on any difficulty",
		Type = "CompleteStory",

		Props = options.Props,

		Goal = options.Range,
		Rewards = {
			ZBucks = {
				Amount = 50 * (options.RewardMultiplier or 1),
			},
			ClassXP = classXP,
		},
	}
end

local function createHW26KillZombieQuest()
	local HALLOWEEN2026 = require(game:GetService("ReplicatedStorage").common.ZS_Shared.EventData.HALLOWEEN2026)
	local killZombieQuest = createKillZombieQuest({
		Range = HALLOWEEN2026.Challenges.Daily.Goal,
		Title = "Halloween: Kill %0d Zombies",
	})
	killZombieQuest.NoMercyHunt = true
	killZombieQuest.Rewards = { Candy = { Amount = HALLOWEEN2026.Challenges.Daily.Candy } }
	return killZombieQuest
end

return {
	HW26_KillZombies = createHW26KillZombieQuest(),
	Daily = {
		createKillZombieQuest({
			Range = { Min = 250, Max = 750 },
			RewardMultiplier = 1,
		}),
		createKillZombieQuest({
			Title = "Headshot %0d Zombies",
			Description = "Kill zombies with headshots",
			TitleFormatKeys = { "Goal" },

			Range = { Min = 100, Max = 200 },
			RewardMultiplier = 1.25,

			Props = { Headshot = true },
		}),

		createCompleteStoryQuest({
			Range = 1,
			RewardMultiplier = 1.5,
			Props = { StoryName = "Random" },
			Description = "Complete any of the story chapters",
			Title = "Complete Any of the %s Chapters",

			TitleFormatKeys = { "StoryName" },
		}),

		createCompleteStoryQuest({
			Range = 1,
			RewardMultiplier = 2.5,
			Props = {
				Modifiers = { Min = 1, Max = 4 },
			},
			Title = "Complete a Story with the Selected Modifiers",
			Description = "%s",

			DescriptionFormatKeys = { "Modifiers" },
		}),

		createCompleteStoryQuest({
			Range = { Min = 1, Max = 3 },
			RewardMultiplier = 1,
		}),
		createCompleteStoryQuest({
			Range = { Min = 1, Max = 2 },
			RewardMultiplier = 2,
			Props = { Class = "RandomClass" },
			Title = "Complete %0d Stories as %s Class",

			TitleFormatKeys = {
				"Goal", "Class",
			},
			Description = "Complete story chapters using a specific class",
		}),
	},
	Weekly = {
		createCompleteStoryQuest({
			Range = { Min = 4, Max = 6 },
			RewardMultiplier = 2,
			Props = { Class = "RandomClass" },
			Title = "Complete %0d Stories as %s Class",

			TitleFormatKeys = {
				"Goal", "Class",
			},
			Description = "Complete story chapters using a specific class",
		}),
		createCompleteStoryQuest({
			Range = { Min = 5, Max = 10 },
			RewardMultiplier = 1,
		}),
		createKillZombieQuest({
			Range = { Min = 2000, Max = 5000 },
			RewardMultiplier = 0.8,
		}),
		createKillZombieQuest({
			Title = "Headshot %0d Zombies",
			Description = "Kill zombies with headshots",
			TitleFormatKeys = { "Goal" },

			Range = { Min = 500, Max = 1000 },
			RewardMultiplier = 1.05,

			Props = { Headshot = true },
		}),

		createCompleteStoryQuest({
			Range = 1,
			RewardMultiplier = 2.5,
			Props = {
				Modifiers = { Min = 3, Max = 5 },
			},
			Title = "Complete a Story with the Selected Modifiers",
			Description = "%s",

			DescriptionFormatKeys = { "Modifiers" },
		}),
	},
	Monthly = {
		createCompleteStoryQuest({
			Range = { Min = 20, Max = 40 },
		}),

		createCompleteStoryQuest({
			Range = { Min = 2, Max = 4 },
			RewardMultiplier = 2,
			Props = { Class = "Assault" },
			Title = "Complete %0d Stories as %s Class",

			TitleFormatKeys = {
				"Goal", "Class",
			},
			Description = "Complete story chapters using a specific class",
		}),
		createCompleteStoryQuest({
			Range = { Min = 2, Max = 4 },
			RewardMultiplier = 2,
			Props = { Class = "Sniper" },
			Title = "Complete %0d Stories as %s Class",

			TitleFormatKeys = {
				"Goal", "Class",
			},
			Description = "Complete story chapters using a specific class",
		}),
		createCompleteStoryQuest({
			Range = { Min = 2, Max = 4 },
			RewardMultiplier = 2,
			Props = { Class = "Medic" },
			Title = "Complete %0d Stories as %s Class",

			TitleFormatKeys = {
				"Goal", "Class",
			},
			Description = "Complete story chapters using a specific class",
		}),
		createCompleteStoryQuest({
			Range = { Min = 2, Max = 4 },
			RewardMultiplier = 2,
			Props = { Class = "Support" },
			Title = "Complete %0d Stories as %s Class",

			TitleFormatKeys = {
				"Goal", "Class",
			},
			Description = "Complete story chapters using a specific class",
		}),
		createKillZombieQuest({
			Range = { Min = 10000, Max = 20000 },
			RewardMultiplier = 0.6,
		}),
		createKillZombieQuest({
			Title = "Headshot %0d Zombies",
			Description = "Kill zombies with headshots",
			TitleFormatKeys = { "Goal" },

			Range = { Min = 2500, Max = 5000 },
			RewardMultiplier = 0.85,

			Props = { Headshot = true },
		}),

		createCompleteStoryQuest({
			Title = "Complete %0d Stories with %0d Modifiers",
			Description = "Complete story chapters with the required number of modifiers",
			TitleFormatKeys = {
				"Goal", "ModifierCount",
			},

			Props = {
				ModifierCount = { Min = 1, Max = 4 },
			},
			RewardMultiplier = 1.25,

			Range = { Min = 2, Max = 4 },
		}),
	},
}