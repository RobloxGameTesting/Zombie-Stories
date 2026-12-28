return {
	Name = "eventforce",
	Description = "Force an event on or off for this server, or clear the override.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "id", Description = "Event ID" },
		{ Type = "string", Name = "mode", Description = "on, off, or clear" },
	},
}