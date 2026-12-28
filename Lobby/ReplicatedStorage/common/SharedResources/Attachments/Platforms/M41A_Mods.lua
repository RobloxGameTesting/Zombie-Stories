local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local M41AMods = {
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
M41AMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
M41AMods[2].PotentialAttachments = Sticker.PotentialAttachments
M41AMods[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
M41AMods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.AmmoModule,
		AttachmentProperties.DamageModule,
	},
}

local Optic = require("../Extensions/Optic")
M41AMods[5].PotentialAttachments = Optic.PotentialAttachments

local Muzzle = require("../Extensions/Muzzle")
M41AMods[6].PotentialAttachments = Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
M41AMods[8].PotentialAttachments = MiscRail.PotentialAttachments

M41AMods[7] = {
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

M41AMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = M41AMods[5].PotentialAttachments,
}

for _, potentialAttachment in M41AMods[8].PotentialAttachments do
	table.insert(M41AMods[7].PotentialAttachments, potentialAttachment)
end

return M41AMods