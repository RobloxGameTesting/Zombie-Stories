return {
	Name = "arcadestart",
	Group = "Debug",
	Description = "Start or restart a map in Arcade Studio. Omit arguments to replay the active map.",
	Args = {
		{
			Type = "string",
			Name = "map",
			Description = "SwarmMall, SwarmStreets, SwarmTrain, ScavengeTown, Survival or GunGame",
			Optional = true,
		},
		{
			Type = "string",
			Name = "difficulty",
			Description = "Easy, Medium, Hard or Nightmare",
			Optional = true,
		},
	},
}