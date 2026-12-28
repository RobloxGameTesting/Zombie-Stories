return {
	Name = "deahch2rnd",
	Description = "Golden Hour Studio staging, party stand-in, safe puzzle and arena status",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "8 | 9 | 10 | hint | vent | answers | status | reset | mate",
		},
		{
			Type = "string",
			Name = "arg",
			Description = "Vent number (1–3) for staging or reset, mate action, or Arena 10 hint beat",
			Optional = true,
		},
		{
			Type = "string",
			Name = "arg2",
			Description = "Destination, office <key> or waypoint number",
			Optional = true,
		},
	},
}