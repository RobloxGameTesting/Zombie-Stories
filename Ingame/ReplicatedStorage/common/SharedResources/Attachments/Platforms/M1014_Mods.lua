local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local M1014Mods = {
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
	[8] = {
		Name = "Misc Rail",
		PotentialAttachments = {},
	},
	[9] = {
		Name = "Top Rail",
		PotentialAttachments = {},
	},
}

local Charm = require("../Extensions/Charm")
M1014Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
M1014Mods[2].PotentialAttachments = Sticker.PotentialAttachments
M1014Mods[3].PotentialAttachments = Sticker.PotentialAttachments

local Optic = require("../Extensions/Optic")
M1014Mods[5].PotentialAttachments = Optic.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
M1014Mods[8].PotentialAttachments = MiscRail.PotentialAttachments

M1014Mods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.Flechette,
		AttachmentProperties["Double Load"],
		AttachmentProperties["Quad Load"],
		AttachmentProperties.Incendiary_Shells,
	},
}

M1014Mods[6] = {
	Name = "Muzzle",
	PotentialAttachments = { AttachmentProperties["Shotgun Suppressor"] },
}

M1014Mods[7] = {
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

M1014Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = M1014Mods[5].PotentialAttachments,
}

return M1014Mods