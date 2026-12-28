return {
	Name = "swarmstage",
	Group = "Debug",
	Description = "Inspect or stage a Swarm or Scavenge round in Arcade Studio.",
	Args = {
		{
			Type = "string",
			Name = "stage",
			Description = "hold, fuel, evac, zombie or timeout",
			Optional = true,
		},
	},
}