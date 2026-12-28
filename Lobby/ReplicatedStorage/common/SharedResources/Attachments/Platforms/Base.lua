local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local Base = {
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
Base[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
Base[2].PotentialAttachments = Sticker.PotentialAttachments
Base[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
Base[4].PotentialAttachments = Perk.PotentialAttachments

local Optic = require("../Extensions/Optic")
Base[5].PotentialAttachments = Optic.PotentialAttachments

local Muzzle = require("../Extensions/Muzzle")
Base[6].PotentialAttachments = Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
Base[8].PotentialAttachments = MiscRail.PotentialAttachments

Base[7] = {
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

Base[9] = {
	Name = "Top Rail",
	PotentialAttachments = Base[5].PotentialAttachments,
}

for _, potentialAttachment in Base[8].PotentialAttachments do
	table.insert(Base[7].PotentialAttachments, potentialAttachment)
end

return Base