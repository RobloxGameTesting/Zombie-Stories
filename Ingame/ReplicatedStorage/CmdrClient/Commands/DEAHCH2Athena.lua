return {
	Name = "deahch2athena",
	Description = "Test Golden Hour's Rooftop (arena 17) fights. To run the whole section from the start use deahch2goto rooftop.",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Default = "spawn",
			Description = "flow (whole section) | entrance | ending | athena | hephaestus | duo | phase2 | move <Name> | hephphase2 | hephmove <Name> | defeat <Athena or Hephaestus> (local Studio) | status | reset",
		},
		{
			Type = "string",
			Name = "move",
			Optional = true,
			Description = "Protector move name for move or hephmove (for example, Wing, Dropkick, Sweep, Misfortune or SteeledSlash).",
		},
	},
}