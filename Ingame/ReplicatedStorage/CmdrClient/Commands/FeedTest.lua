return {
	Name = "feedtest",
	Aliases = {},
	Description = "Studio/test universe only: fires sample system messages at you (info, success, error, important, banner, keyed, spam, all)",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "mode",
			Description = "info | success | error | important | banner | keyed | spam | all",
			Optional = true,
			Default = "all",
		},
	},
}