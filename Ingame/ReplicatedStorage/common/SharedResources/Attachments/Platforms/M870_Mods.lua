local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local M870Mods = {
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
	[5] = {
		Name = "Optic",
		PotentialAttachments = {},
	},
	[9] = {
		Name = "Top Rail",
		PotentialAttachments = {},
	},
}

local Charm = require("../Extensions/Charm")
M870Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
M870Mods[2].PotentialAttachments = Sticker.PotentialAttachments
M870Mods[3].PotentialAttachments = Sticker.PotentialAttachments

local Optic = require("../Extensions/Optic")
M870Mods[5].PotentialAttachments = Optic.PotentialAttachments

M870Mods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.Flechette,
		AttachmentProperties.Quickload,
		AttachmentProperties.Stormblitz,
		AttachmentProperties.Incendiary_Shells,
	},
}

M870Mods[6] = {
	Name = "Muzzle",
	PotentialAttachments = { AttachmentProperties["Shotgun Suppressor"] },
}

M870Mods[7] = {
	Name = "Bottom Rail",
	PotentialAttachments = {
		AttachmentProperties["Angled Grip"],
		AttachmentProperties["Vertical Grip"],
		AttachmentProperties["Stubby Grip"],
		AttachmentProperties["Skeleton Grip"],
		AttachmentProperties["Folding Grip"],
		AttachmentProperties["RK-1 Grip"],
	},
}

M870Mods[8] = {
	Name = "Misc Rail",
	PotentialAttachments = { AttachmentProperties["Point Aim"] },
}
M870Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = M870Mods[5].PotentialAttachments,
}

return M870Mods