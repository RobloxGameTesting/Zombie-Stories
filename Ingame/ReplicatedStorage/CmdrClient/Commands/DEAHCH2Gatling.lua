return {
	Name = "deahch2gatling",
	Description = "Stage or inspect the Golden Hour Gatling Gunner in Studio.",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "start | reset | status | unmask | falter",
			Optional = true,
			Default = "start",
		},
	},
}