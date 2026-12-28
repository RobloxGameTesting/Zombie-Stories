return {
	Name = "deahch2arena14",
	Description = "COO Lobby debug: protocol, stage, start, reset, status or solve",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "protocol, stage, start, reset, status or solve",
			Default = "status",
		},
		{
			Type = "string",
			Name = "part",
			Description = "Protocol step, puzzle stage or step to solve",
			Optional = true,
		},
	},
}