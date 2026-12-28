local Probabilities = require(script.Parent.Parent:WaitForChild("Probabilities"))

return {
	CrateId = "WorldCup",
	DisplayName = "World Cup Lootbox",
	Tier = "Special",
	Slot = "WorldCup",
	Price = 3000,
	ProbabilityTable = Probabilities.WorldCup,
	ImageId = "rbxassetid://124117881922761",
	Enabled = false,

	Items = {
		"1336",
		"1337",
		"1338",
		"1339",
		"1340",
		"1341",
		"1342",
		"1343",
	},
}