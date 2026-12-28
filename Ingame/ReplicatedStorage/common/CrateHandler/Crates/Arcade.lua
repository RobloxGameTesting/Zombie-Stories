local Probabilities = require(script.Parent.Parent:WaitForChild("Probabilities"))

return {
	CrateId = "Arcade",
	DisplayName = "Arcade Lootbox",
	Tier = "Special",
	Slot = "Arcade",
	Price = 2500,
	ProbabilityTable = Probabilities.Default,
	ImageId = "rbxassetid://74786715491271",

	Items = {
		"1297",
		"1298",
		"2125",
		"2130",
		"2131",

		"1296",
		"2124",

		"1259",
		"2110",
		"2111",
		"3093",

		"1255",
		"1256",
		"1257",
	},
}