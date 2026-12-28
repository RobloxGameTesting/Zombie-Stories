return {
	Name = "deahch2doors",
	Description = "Inspect and stage Golden Hour proximity doors in Studio.",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "list | goto | unlock | lock | reset",
			Optional = true,
			Default = "list",
		},
		{ Type = "string", Name = "key", Description = "Key from list, or security", Optional = true },
		{ Type = "string", Name = "side", Description = "Doorway side a or b", Optional = true },
	},
}