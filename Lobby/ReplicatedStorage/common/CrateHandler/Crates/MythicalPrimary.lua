local Probabilities = require(script.Parent.Parent:WaitForChild("Probabilities"))

return {
	CrateId = "MythicalPrimary",
	DisplayName = "Primary Lootbox",
	Tier = "Mythical",
	Slot = "Primary",
	Price = 5000,
	ProbabilityTable = Probabilities.Mythical,
	ImageId = "rbxassetid://79087028007940",
	SharesPoolWith = "Primary",
}