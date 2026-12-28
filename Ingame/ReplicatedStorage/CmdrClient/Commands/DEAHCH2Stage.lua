return {
	Name = "deahch2stage",
	Description = "Stage a Golden Hour test or show the current stage.",
	Group = "Debug",
	Args = {
		{
			Type = "deahch2StageName",
			Name = "name",
			Description = "Choose a stage or none to return to Intro.",
			Optional = true,
		},
	},
}