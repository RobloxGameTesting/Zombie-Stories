return {
	Name = "deahch2arena",
	Description = "Golden Hour arena testing commands",
	Group = "Debug",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "status | goto | vent | skip | clear | alarm | timescale | gatecodes | executive | answers | give | workstation",
			Optional = true,
			Default = "status",
		},
		{
			Type = "string",
			Name = "value",
			Description = "workstation north | south | split | upstairs, area id, vent west | east, time scale, or gatecodes status | solveA | solveB | solveall | hint or executive stage | status | clear",
			Optional = true,
		},
	},
}