local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local ASVALMods = {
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
ASVALMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
ASVALMods[2].PotentialAttachments = Sticker.PotentialAttachments
ASVALMods[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
ASVALMods[4].PotentialAttachments = Perk.PotentialAttachments

local Optic = require("../Extensions/Optic")
ASVALMods[5].PotentialAttachments = Optic.PotentialAttachments

ASVALMods[7] = {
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
ASVALMods[8].PotentialAttachments = MiscRail.PotentialAttachments

ASVALMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = ASVALMods[5].PotentialAttachments,
}
ASVALMods[10] = {
	Name = "Magazine",
	PotentialAttachments = { AttachmentProperties["AS VAL Extended Magazine"] },
}

for _, potentialAttachment in ASVALMods[8].PotentialAttachments do
	table.insert(ASVALMods[7].PotentialAttachments, potentialAttachment)
end

return ASVALMods