local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local M2011Mods = {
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
M2011Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
M2011Mods[2].PotentialAttachments = Sticker.PotentialAttachments
M2011Mods[3].PotentialAttachments = Sticker.PotentialAttachments

M2011Mods[4] = {
	Name = "Perk",
	PotentialAttachments = { AttachmentProperties.AP },
}

M2011Mods[6] = {
	Name = "Muzzle",
	PotentialAttachments = {
		AttachmentProperties["Light Suppressor"],
		AttachmentProperties["Osprey Suppressor"],
		AttachmentProperties["Pistol Muzzle Brake"],
		AttachmentProperties["Pistol Compensator"],
	},
}

M2011Mods[8] = {
	Name = "Misc Rail",
	PotentialAttachments = {
		AttachmentProperties["Green Laser"],
		AttachmentProperties["Small Flashlight"],
	},
}

M2011Mods[10] = {
	Name = "Pistol Rail",
	PotentialAttachments = {
		AttachmentProperties["Small Flashlight"],
		AttachmentProperties["Orange Laser"],
	},
}

return M2011Mods