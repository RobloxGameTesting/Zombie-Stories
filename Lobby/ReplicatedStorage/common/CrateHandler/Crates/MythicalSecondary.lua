local Probabilities = require(script.Parent.Parent:WaitForChild("Probabilities"))

return {
	CrateId = "MythicalSecondary",
	DisplayName = "Secondary Lootbox",
	Tier = "Mythical",
	Slot = "Secondary",
	Price = 5000,
	ProbabilityTable = Probabilities.Mythical,
	ImageId = "rbxassetid://81696562116264",
	SharesPoolWith = "Secondary",
}