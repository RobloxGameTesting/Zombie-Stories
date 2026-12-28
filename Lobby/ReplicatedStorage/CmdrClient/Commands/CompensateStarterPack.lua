local ZS_Shared = game.ReplicatedStorage.common:WaitForChild("ZS_Shared")
local StarterPackOffer = require(ZS_Shared:WaitForChild("Data"):WaitForChild("StarterPackOffer"))

return {
	Name = "compensatestarterpack",
	Description = "Gives a player the contents of the Starter Pack (" .. StarterPackOffer.GetFormattedZBucks()
		.. " ZBucks + 3 free crates) as compensation",
	Group = "Items",
	Args = {
		{ Type = "playerId", Name = "target", Description = "Player to compensate" },
	},
}