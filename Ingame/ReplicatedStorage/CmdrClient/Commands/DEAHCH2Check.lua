return {
	Name = "deahch2check",
	Group = "Debug",
	Description = "Inspect Golden Hour progress or exercise a party wipe in local Studio",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "status | wipe | roof",
			Optional = true,
			Default = "status",
		},
	},
}