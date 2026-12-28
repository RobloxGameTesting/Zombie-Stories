local Probabilities = require(script.Parent.Parent:WaitForChild("Probabilities"))

return {
	CrateId = "Outfit",
	DisplayName = "Outfit Lootbox",
	Tier = "Outfit",
	Slot = "Outfit",
	Price = 3000,
	ProbabilityTable = Probabilities.Outfit,
	ImageId = "rbxassetid://132639764670163",
	ExcludeOwned = true,

	Items = {
		"4004",
		"4005",
		"4006",
		"4007",
		"4008",
		"4009",
		"4010",
		"4011",
		"4012",
		"4013",
	},
}