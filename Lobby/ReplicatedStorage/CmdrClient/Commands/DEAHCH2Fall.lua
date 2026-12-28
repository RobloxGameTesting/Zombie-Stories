return {
	Name = "deahch2fall",
	Description = "Check your Golden Hour rig, simulate a fall, or rebuild at the playable checkpoint.",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "status | drop | recover",
			Optional = true,
		},
	},
}