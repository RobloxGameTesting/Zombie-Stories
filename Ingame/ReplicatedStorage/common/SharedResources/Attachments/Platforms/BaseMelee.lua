require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local BaseMelee = {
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

local Charm = require("../Extensions/Charm")
BaseMelee[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
BaseMelee[2].PotentialAttachments = Sticker.PotentialAttachments
BaseMelee[3].PotentialAttachments = Sticker.PotentialAttachments

return BaseMelee