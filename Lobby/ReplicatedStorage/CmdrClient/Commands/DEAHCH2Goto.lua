return {
	Name = "deahch2goto",
	Aliases = { "ch2goto" },
	Description = "Teleport to a Golden Hour section with Michael and Fae until the rooftop; sections with encounter hooks also start their encounter.",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "section",
			Description = "list | spawn | arena number or room Id",
			Optional = true,
			Default = "list",
		},
		{
			Type = "players",
			Name = "targets",
			Description = "Players to teleport (default yourself)",
			Optional = true,
		},
	},
}