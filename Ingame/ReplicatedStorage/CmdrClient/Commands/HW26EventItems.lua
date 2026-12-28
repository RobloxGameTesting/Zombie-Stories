return {
	Name = "hw26eventitems",
	Description = "Studio only (local place file): give yourself every Halloween 2026 event item to check trading.",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "mode",
			Description = "give (tradable, default), legacy (untradable, like pre-fix tester saves) or repair",
			Optional = true,
		},
	},
}