local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local AR15Mods = {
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
AR15Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
AR15Mods[2].PotentialAttachments = Sticker.PotentialAttachments
AR15Mods[3].PotentialAttachments = Sticker.PotentialAttachments

AR15Mods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.AP,
		AttachmentProperties.HP,
		AttachmentProperties.AR15_SHARPS,
	},
}

local Optic = require("../Extensions/Optic")
AR15Mods[5].PotentialAttachments = Optic.PotentialAttachments

local Muzzle = require("../Extensions/Muzzle")
AR15Mods[6].PotentialAttachments = Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
AR15Mods[8].PotentialAttachments = MiscRail.PotentialAttachments

AR15Mods[7] = {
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

AR15Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = AR15Mods[5].PotentialAttachments,
}

for _, potentialAttachment in AR15Mods[8].PotentialAttachments do
	table.insert(AR15Mods[7].PotentialAttachments, potentialAttachment)
end

return AR15Mods