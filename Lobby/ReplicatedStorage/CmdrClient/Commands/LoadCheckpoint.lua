return {
	Name = "loadcheckpoint",
	Aliases = { "lcp" },
	Description = "Loads the checkpoint with the given key",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "checkpointKey", Description = "The checkpoint's key" },
	},
}