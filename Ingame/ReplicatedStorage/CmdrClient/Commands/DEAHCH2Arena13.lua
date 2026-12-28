return {
	Name = "deahch2arena13",
	Description = "Stage and inspect the Golden Hour Assembly (Debug permissions)",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "start | handoff | search | exterior | gate | inside | computer | hold | vent | vault | status | reset | skip",
			Optional = true,
			Default = "start",
		},
		{ Type = "integer", Name = "players", Description = "Party size (positive integer)", Optional = true },
		{
			Type = "integer",
			Name = "difficulty",
			Description = "Easy=0, Medium=1, Hard=2, Nightmare=3",
			Optional = true,
		},
	},
}