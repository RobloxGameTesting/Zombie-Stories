return {
	Name = "invisible",
	Aliases = { "invis" },
	Description = "Toggles invisibility for the player: enemies stop targeting them and they render translucent",
	Group = "Debug",
	Args = {
		{ Type = "player", Name = "target", Description = "The player to toggle invisibility for" },
	},
}