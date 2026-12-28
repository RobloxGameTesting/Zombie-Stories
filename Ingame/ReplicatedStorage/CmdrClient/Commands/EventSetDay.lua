return {
	Name = "eventsetday",
	Description = "Shift the event day for everyone on this server.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "id", Description = "Event ID" },
		{
			Type = "integer",
			Name = "days",
			Description = "Signed days to advance (default +1)",
			Optional = true,
		},
	},
}