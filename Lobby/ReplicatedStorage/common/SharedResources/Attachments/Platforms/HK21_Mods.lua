local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local HK21Mods = {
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
HK21Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
HK21Mods[2].PotentialAttachments = Sticker.PotentialAttachments
HK21Mods[3].PotentialAttachments = Sticker.PotentialAttachments

HK21Mods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.AP,
		AttachmentProperties.HP,
		AttachmentProperties.HK21_APBelt,
	},
}

local Optic = require("../Extensions/Optic")
HK21Mods[5].PotentialAttachments = Optic.PotentialAttachments

local Muzzle = require("../Extensions/Muzzle")
HK21Mods[6].PotentialAttachments = Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
HK21Mods[8].PotentialAttachments = MiscRail.PotentialAttachments

HK21Mods[7] = {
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

HK21Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = HK21Mods[5].PotentialAttachments,
}

for _, potentialAttachment in HK21Mods[8].PotentialAttachments do
	table.insert(HK21Mods[7].PotentialAttachments, potentialAttachment)
end

return HK21Mods