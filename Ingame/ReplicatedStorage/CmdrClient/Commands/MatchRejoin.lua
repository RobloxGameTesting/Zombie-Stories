return {
	Name = "matchrejoin",
	Description = "Preview the lobby offer or simulate returning to this Story after a disconnect",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "action", Description = "preview, disconnect, status or reset" },
		{
			Type = "integer",
			Name = "seconds",
			Description = "Simulated seconds offline (default 5)",
			Optional = true,
		},
	},
}