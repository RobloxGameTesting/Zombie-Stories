local Probabilities = require(script.Parent.Parent:WaitForChild("Probabilities"))

return {
	CrateId = "Cyberpunk",
	DisplayName = "Cyberpunk Lootbox",
	Tier = "Special",
	Slot = "Cyberpunk",
	Currency = "Robux",
	ProductKey = "CyberpunkCrate",
	ProductKeyMulti = "CyberpunkCrate5",
	ProbabilityTable = Probabilities.Cyberpunk,
	ImageId = "rbxassetid://85173607578751",

	Items = {
		"1346",
		"2158",
		"3117",

		"2157",
		"3116",

		"1345",
	},
}