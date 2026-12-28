return {
	Name = "deahcompanions",
	Description = "Stage Michael and Fae or report their movement gates in Golden Hour Studio playtests",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "mode",
			Description = "follow, fight, horde, obstacle, gates, or off",
		},
		{
			Type = "string",
			Name = "prop",
			Description = "Michael or Fae for a solo fight, couch, desk, jamb, wall, or corner for obstacle, reset for gates",
			Optional = true,
		},
		{
			Type = "string",
			Name = "variant",
			Description = "moving (optional, for obstacle jamb or corner)",
			Optional = true,
		},
	},
}