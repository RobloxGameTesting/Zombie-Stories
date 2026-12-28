return {
	Name = "objecthpmode",
	Group = "Debug",
	Description = "Set the display mode of active object health bars in Studio.",
	Args = {
		{ Type = "string", Name = "mode", Description = "Damaged, Always, or Proximity" },
		{
			Type = "number",
			Name = "distance",
			Description = "Proximity radius in studs",
			Optional = true,
		},
	},
}