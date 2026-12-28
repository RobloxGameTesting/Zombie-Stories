return {
	Name = "shownodes",
	Aliases = { "nodes" },
	Description = "Draws the node map the pathfinder is using on your client. Run hidenodes to clear it.",
	Group = "Debug",
	Args = {
		{
			Type = "number",
			Name = "radius",
			Description = "Studs around you to draw, or 0 for the whole map",
			Default = 0,
		},
		{
			Type = "integer",
			Name = "bodyClass",
			Description = "Body class whose unusable nodes are drawn red: 0 Normal, 1 Large, 2 Huge",
			Default = 2,
		},
	},
}