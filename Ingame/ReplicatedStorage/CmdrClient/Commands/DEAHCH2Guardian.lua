return {
	Name = "deahch2guardian",
	Description = "Golden Hour Arena 15 Guardian: start, status, reset or summon (split alias)",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "start | status | reset | ram | shockwave | summon (alias split)",
			Optional = true,
			Default = "start",
		},
	},
}