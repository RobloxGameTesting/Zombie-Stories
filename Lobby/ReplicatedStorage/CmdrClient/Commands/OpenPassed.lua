return {
	Name = "openpassed",
	Description = "Open story routes passed in a Rojo Studio test window",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "stateOrCheckpoint",
			Description = "State name or checkpoint index (defaults to current progress)",
			Optional = true,
		},
	},
}