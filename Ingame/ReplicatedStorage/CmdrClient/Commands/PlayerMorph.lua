return {
	Name = "playermorph",
	Aliases = { "pmorph" },
	Description = "Dresses a player in any Roblox user's avatar through OutfitMorph, to check how avatar accessories load in game. Respawning restores their own avatar",
	Group = "Debug",
	Args = {
		{
			Type = "player",
			Name = "target",
			Description = "The player to dress",
		},
		{
			Type = "string",
			Name = "username",
			Description = "The Roblox username whose avatar to copy",
		},
	},
}