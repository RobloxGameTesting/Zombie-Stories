return {
	Name = "hw26droptoday",
	Description = "Set today's saved candy drop count (daily cap testing).",
	Group = "Debug",
	Args = {
		{
			Type = "integer",
			Name = "amount",
			Description = "Candy counted toward today's drop cap (0 or more)",
		},
	},
}