return {
	Name = "grapple",
	Aliases = {},
	Description = "Toggles a grapple on a player with no enemy attached, to test the struggle minigame. Running it again releases them",
	Group = "Debug",
	Args = {
		{
			Type = "player",
			Name = "target",
			Description = "The player to grapple",
		},
		{
			Type = "integer",
			Name = "hits",
			Description = "Circles a perfect escape takes (default 12)",
			Optional = true,
		},
		{
			Type = "number",
			Name = "chipDamage",
			Description = "Damage taken every second while held (default 0)",
			Optional = true,
		},
	},
}