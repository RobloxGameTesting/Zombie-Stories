return {
	Name = "deahch2amplifier",
	Description = "Golden Hour Amplifier test in the CEO Lobby",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "action", Description = "start/spawn/slasher/warcry/kill/status/reset" },
		{
			Type = "integer",
			Name = "index",
			Description = "Amplifier index for kill",
			Optional = true,
		},
	},
}