return {
	Name = "hw26spawndrop",
	Description = "Spawn a collectible candy drop in front of you (same path as a kill).",
	Group = "Debug",
	Args = {
		{ Type = "integer", Name = "amount", Description = "Candy in the drop (default 4)", Optional = true },
		{
			Type = "number",
			Name = "distance",
			Description = "Studs in front of you (default 25)",
			Optional = true,
		},
	},
}