local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local AK12Mods = {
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
AK12Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
AK12Mods[2].PotentialAttachments = Sticker.PotentialAttachments
AK12Mods[3].PotentialAttachments = Sticker.PotentialAttachments

AK12Mods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.AP,
		AttachmentProperties.HP,
		AttachmentProperties.AK12_Automode,
		AttachmentProperties.AK12_Gravburst,
	},
}

local Optic = require("../Extensions/Optic")
AK12Mods[5].PotentialAttachments = Optic.PotentialAttachments

local Muzzle = require("../Extensions/Muzzle")
AK12Mods[6].PotentialAttachments = Muzzle.PotentialAttachments

AK12Mods[7] = {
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

local MiscRail = require("../Extensions/MiscRail")
AK12Mods[8].PotentialAttachments = MiscRail.PotentialAttachments

AK12Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = AK12Mods[5].PotentialAttachments,
}

for _, potentialAttachment in AK12Mods[8].PotentialAttachments do
	table.insert(AK12Mods[7].PotentialAttachments, potentialAttachment)
end

return AK12Mods