return {
	Name = "hw26give",
	Description = "Give yourself candy (balance or pending).",
	Group = "Debug",
	Args = {
		{ Type = "integer", Name = "amount", Description = "Positive candy amount" },
		{
			Type = "string",
			Name = "destination",
			Description = "balance or pending",
			Optional = true,
		},
	},
}