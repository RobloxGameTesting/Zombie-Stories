return {
	Name = "deahch2windows",
	Description = "Inspect and stage Golden Hour's entry windows in Studio.",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "status | skipboxes | reset",
			Optional = true,
			Default = "status",
		},
	},
}