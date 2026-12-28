return {
	Name = "eventspawndrop",
	Description = "Spawn an event currency drop in front of you.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "id", Description = "Event ID" },
		{ Type = "integer", Name = "amount", Description = "Currency in the drop (default 4)", Optional = true },
		{
			Type = "number",
			Name = "distance",
			Description = "Studs in front of you (default 25)",
			Optional = true,
		},
	},
}