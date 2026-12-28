return {
	Name = "eventrank",
	Description = "Set rank without rewards for a configured event in Studio or its test universe.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "id", Description = "Event ID" },
		{ Type = "integer", Name = "rank", Description = "Event rank" },
	},
}