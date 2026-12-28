return {
	Name = "deahch2arena1516",
	Description = "Golden Hour CEO arenas: start 15|16, status, reset, killamps, takekeycard Equinox|Adversary, killboss Equinox|Adversary|Guardian",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "start/status/reset/killamps, takekeycard Equinox|Adversary/killboss",
		},
		{
			Type = "string",
			Name = "target",
			Description = "Arena number or boss name",
			Optional = true,
		},
	},
}