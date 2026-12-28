return {
	Name = "eventdroptoday",
	Description = "Set your saved drop count for today.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "id", Description = "Event ID" },
		{ Type = "integer", Name = "amount", Description = "Saved drops today (0 or more)" },
	},
}