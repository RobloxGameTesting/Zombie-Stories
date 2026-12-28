return {
	Name = "deahch2arena11",
	Description = "Stage or inspect the Golden Hour Prestigious Beamer encounter",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "start | status | killboss | reset",
			Optional = true,
			Default = "start",
		},
		{ Type = "integer", Name = "players", Description = "HP and starting horde player count", Optional = true },
		{
			Type = "integer",
			Name = "difficulty",
			Description = "Easy=0, Medium=1, Hard=2, Nightmare=3",
			Optional = true,
		},
	},
}