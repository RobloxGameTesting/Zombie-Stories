return {
	Name = "godmode",
	Aliases = { "gm" },
	Description = "Toggles god mode for the player",
	Group = "Debug",
	Args = {
		{ Type = "player", Name = "target", Description = "The player to activate god mode for" },
	},
}