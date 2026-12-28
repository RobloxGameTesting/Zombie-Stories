local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local BaseSMG = {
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
	[4] = {
		Name = "Perk",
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
BaseSMG[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
BaseSMG[2].PotentialAttachments = Sticker.PotentialAttachments
BaseSMG[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
BaseSMG[4].PotentialAttachments = Perk.PotentialAttachments

local Optic = require("../Extensions/Optic")
BaseSMG[5].PotentialAttachments = Optic.PotentialAttachments

local SMG_Muzzle = require("../Extensions/SMG_Muzzle")
BaseSMG[6].PotentialAttachments = SMG_Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
BaseSMG[8].PotentialAttachments = MiscRail.PotentialAttachments

BaseSMG[7] = {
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

BaseSMG[9] = {
	Name = "Top Rail",
	PotentialAttachments = BaseSMG[5].PotentialAttachments,
}

for _, potentialAttachment in BaseSMG[8].PotentialAttachments do
	table.insert(BaseSMG[7].PotentialAttachments, potentialAttachment)
end

return BaseSMG