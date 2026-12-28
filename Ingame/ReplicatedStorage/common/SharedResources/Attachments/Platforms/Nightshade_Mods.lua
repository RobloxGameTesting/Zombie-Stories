local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local NightshadeMods = {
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
NightshadeMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
NightshadeMods[2].PotentialAttachments = Sticker.PotentialAttachments
NightshadeMods[3].PotentialAttachments = Sticker.PotentialAttachments

local Optic = require("../Extensions/Optic")
NightshadeMods[5].PotentialAttachments = Optic.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
NightshadeMods[8].PotentialAttachments = MiscRail.PotentialAttachments

NightshadeMods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.Flechette,
		AttachmentProperties.Incendiary_Shells,
	},
}

NightshadeMods[6] = {
	Name = "Muzzle",
	PotentialAttachments = { AttachmentProperties["Shotgun Suppressor"] },
}

NightshadeMods[7] = {
	Name = "Bottom Rail",
	PotentialAttachments = {
		AttachmentProperties["Angled Grip"],
		AttachmentProperties["Vertical Grip"],
		AttachmentProperties["Stubby Grip"],
		AttachmentProperties["Skeleton Grip"],
		AttachmentProperties["Folding Grip"],
		AttachmentProperties["RK-1 Grip"],
		AttachmentProperties["Grip Bipod"],
	},
}

NightshadeMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = NightshadeMods[5].PotentialAttachments,
}
NightshadeMods[10] = {
	Name = "Magazine",
	PotentialAttachments = { AttachmentProperties[".410 Extended Magazine"] },
}

return NightshadeMods