return {
	Name = "deahch2nuisance",
	Description = "Golden Hour Nuisance test: start with a Gatling Gunner, solo, status or stop",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "start | solo | status | stop",
			Optional = true,
			Default = "start",
		},
	},
}