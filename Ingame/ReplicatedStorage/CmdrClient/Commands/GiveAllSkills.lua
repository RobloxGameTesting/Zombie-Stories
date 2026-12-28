return {
	Name = "giveallskills",
	Aliases = { "maxskills" },
	Description = "Gives all skills at max rank to a player",
	Group = "Debug",
	Args = {
		{
			Type = "player",
			Name = "target",
			Description = "The player to give all skills to",
			Optional = true,
		},
	},
}