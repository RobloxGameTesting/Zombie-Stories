local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local HatchetMods = {
	[1] = {
		Name = "Charm",
		PotentialAttachments = {},
	},
	[2] = {
		Name = "Sticker",
		PotentialAttachments = {},
	},
	[3] = {
		Name = "Sticker 2",
		PotentialAttachments = {},
	},
}
HatchetMods[4] = {
	Name = "Perk",
	PotentialAttachments = { AttachmentProperties.Hatchet_ArmorBreaker },
}

local Charm = require("../Extensions/Charm")
HatchetMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
HatchetMods[2].PotentialAttachments = Sticker.PotentialAttachments
HatchetMods[3].PotentialAttachments = Sticker.PotentialAttachments

return HatchetMods