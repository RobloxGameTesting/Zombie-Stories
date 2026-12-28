local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local ShAK12Mods = {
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
		Name = "Magazine",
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
ShAK12Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
ShAK12Mods[2].PotentialAttachments = Sticker.PotentialAttachments
ShAK12Mods[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")

ShAK12Mods[4].PotentialAttachments = {
	AttachmentProperties.HP,
	AttachmentProperties.AP,
	AttachmentProperties["More Mags"],
}

local Optic = require("../Extensions/Optic")
ShAK12Mods[5].PotentialAttachments = Optic.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
ShAK12Mods[8].PotentialAttachments = MiscRail.PotentialAttachments

ShAK12Mods[6].PotentialAttachments = { AttachmentProperties["Ext. Magazines"] }

ShAK12Mods[7] = {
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

ShAK12Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = ShAK12Mods[5].PotentialAttachments,
}

for _, potentialAttachment in ShAK12Mods[8].PotentialAttachments do
	table.insert(ShAK12Mods[7].PotentialAttachments, potentialAttachment)
end

return ShAK12Mods