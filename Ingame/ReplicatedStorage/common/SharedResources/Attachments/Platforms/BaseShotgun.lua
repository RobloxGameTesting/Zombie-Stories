local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local BaseShotgun = {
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
BaseShotgun[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
BaseShotgun[2].PotentialAttachments = Sticker.PotentialAttachments
BaseShotgun[3].PotentialAttachments = Sticker.PotentialAttachments

local Optic = require("../Extensions/Optic")
BaseShotgun[5].PotentialAttachments = Optic.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
BaseShotgun[8].PotentialAttachments = MiscRail.PotentialAttachments

BaseShotgun[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.Flechette,
		AttachmentProperties.Incendiary_Shells,
	},
}

BaseShotgun[6] = {
	Name = "Muzzle",
	PotentialAttachments = { AttachmentProperties["Shotgun Suppressor"] },
}

BaseShotgun[7] = {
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

BaseShotgun[9] = {
	Name = "Top Rail",
	PotentialAttachments = BaseShotgun[5].PotentialAttachments,
}

return BaseShotgun