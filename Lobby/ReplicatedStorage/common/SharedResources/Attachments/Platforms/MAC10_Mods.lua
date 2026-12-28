local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local MAC10Mods = {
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
	[6] = {
		Name = "Muzzle",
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
MAC10Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
MAC10Mods[2].PotentialAttachments = Sticker.PotentialAttachments
MAC10Mods[3].PotentialAttachments = Sticker.PotentialAttachments

MAC10Mods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.HP,
		AttachmentProperties.AP,
		AttachmentProperties.MAC10_MoreMags,
	},
}

local Optic = require("../Extensions/Optic")
MAC10Mods[5].PotentialAttachments = Optic.PotentialAttachments

local SMG_Muzzle = require("../Extensions/SMG_Muzzle")
MAC10Mods[6].PotentialAttachments = SMG_Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
MAC10Mods[8].PotentialAttachments = MiscRail.PotentialAttachments

MAC10Mods[7] = {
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

MAC10Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = MAC10Mods[5].PotentialAttachments,
}

for _, potentialAttachment in MAC10Mods[8].PotentialAttachments do
	table.insert(MAC10Mods[7].PotentialAttachments, potentialAttachment)
end

return MAC10Mods