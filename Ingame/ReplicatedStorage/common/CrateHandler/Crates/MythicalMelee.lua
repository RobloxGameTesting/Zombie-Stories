local Probabilities = require(script.Parent.Parent:WaitForChild("Probabilities"))

return {
	CrateId = "MythicalMelee",
	DisplayName = "Melee Lootbox",
	Tier = "Mythical",
	Slot = "Melee",
	Price = 9000,
	ProbabilityTable = Probabilities.Mythical,
	ImageId = "rbxassetid://94501769745526",
	SharesPoolWith = "Melee",
}