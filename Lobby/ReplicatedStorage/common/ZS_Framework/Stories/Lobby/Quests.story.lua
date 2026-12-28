local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)

local controls = { Visible = true }

local QuestsMenu = require("../../UI/Components/Quests/QuestsMenu")

return {
	fusion = Fusion,
	controls = controls,
	summary = "A wide window with a title and close button.",
	story = function(props)
		return QuestsMenu({
			scope = props.scope:innerScope(fusion_utils),

			Parent = props.target,

			OnClickClose = function()
				controls.Visible = false
			end,

			QuestCategories = {
				Daily = {
					LayoutOrder = 1,
					NextReset = os.time() + 1000,
					List = {
						Quest1 = {
							Title = "Main Quest 1",
							Description = "Description for Main Quest 1",
							IsCompleted = false,
							IsClaimed = false,
							Progress = { Current = 2, Goal = 5 },
							LayoutOrder = 1,

							Rewards = {
								ZBucks = { Amount = 100 },
								ClassXP = {
									Amount = 50,
									Type = "Assault",
								},
							},
						},
						Quest2 = {
							Title = "Main Quest 2",
							Description = "Description for Main Quest 2",
							IsCompleted = false,
							IsClaimed = false,
							Progress = { Current = 0, Goal = 1 },
							LayoutOrder = 2,

							Rewards = {
								ZBucks = { Amount = 100 },
								ClassXP = {
									Amount = 50,
									Type = "Support",
								},
							},
						},
						Quest3 = {
							Title = "Main Quest 3",
							Description = "Description for Main Quest 3",
							IsCompleted = false,
							IsBonus = true,
							IsClaimed = false,
							Progress = { Current = 4, Goal = 5 },
							LayoutOrder = 2,

							Rewards = {
								ZBucks = { Amount = 100 },
								ClassXP = {
									Amount = 50,
									Type = "Sniper",
								},
							},
						},
						Quest4 = {
							Title = "Main Quest 4",
							Description = "Description for Main Quest 4",
							IsCompleted = true,
							IsClaimed = false,
							Progress = { Current = 5, Goal = 5 },
							LayoutOrder = 2,

							Rewards = {
								ZBucks = { Amount = 100 },
								ClassXP = {
									Amount = 50,
									Type = "Medic",
								},
							},
						},
						Quest6 = {
							Title = "Complete a Story with the Selected Modifiers",
							Description = "Super Quick Attack Zombies, Extra Zombies, Take More Damage, Fast Zombies",
							IsCompleted = false,
							IsClaimed = false,

							Progress = { Current = 0, Goal = 1 },
							LayoutOrder = 2,

							Props = {
								Modifiers = {
									SuperQuickAttackZombies = true,
									ExtraZombies = true,
									TakeMoreDamage = true,
									FastZombies = true,
								},
							},
							Rewards = {
								ZBucks = { Amount = 250 },
								ClassXP = {
									Amount = 125,
									Type = "Assault",
								},
							},
						},
						Quest5 = {
							Title = "Main Quest 5",
							Description = "Description for Main Quest 5",
							IsCompleted = true,
							IsClaimed = true,
							Progress = { Current = 5, Goal = 5 },
							LayoutOrder = 2,

							Rewards = {
								ZBucks = { Amount = 100 },
								ClassXP = {
									Amount = 50,
									Type = "Medic",
								},
							},
						},
					},
					Bonus = {
						QuestsToComplete = 5,
						QuestsCompleted = 0,
						IsClaimed = false,
						Rewards = {
							ZBucks = { Amount = 500 },
							ClassXP = {
								Amount = 250,
								Type = "Medic",
							},
						},
					},
				},
				Weekly = {
					LayoutOrder = 2,
					NextReset = os.time() + 10_000_000,
					List = {
						Quest1 = {
							Title = "Main Quest 1",
							Description = "Description for Main Quest 1",
							IsCompleted = false,
							IsClaimed = false,
							Progress = { Current = 2, Goal = 5 },
							LayoutOrder = 1,

							Rewards = {
								ZBucks = { Amount = 100 },
								ClassXP = {
									Amount = 50,
									Type = "Medic",
								},
							},
						},
					},
					Bonus = {
						QuestsToComplete = 5,
						QuestsCompleted = 0,
						IsClaimed = false,
						Rewards = {
							ZBucks = { Amount = 500 },
							ClassXP = {
								Amount = 250,
								Type = "Medic",
							},
						},
					},
				},
				Monthly = {
					LayoutOrder = 3,
					NextReset = os.time() + 20_000_000,
					List = {
						Quest1 = {
							Title = "Monthly Quest",
							Description = "Complete objectives throughout the month.",
							IsCompleted = false,
							Progress = { Current = 1, Goal = 10 },
							LayoutOrder = 1,

							Rewards = {
								ZBucks = { Amount = 250 },
								ClassXP = { Amount = 100, Type = "Medic" },
							},
						},
					},
				},
			},
		})
	end,
}