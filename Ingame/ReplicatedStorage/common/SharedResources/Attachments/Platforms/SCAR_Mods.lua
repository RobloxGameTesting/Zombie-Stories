local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local SCARMods = {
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
SCARMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
SCARMods[2].PotentialAttachments = Sticker.PotentialAttachments
SCARMods[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
SCARMods[4].PotentialAttachments = Perk.PotentialAttachments

local Optic = require("../Extensions/Optic")
SCARMods[5].PotentialAttachments = Optic.PotentialAttachments

local Muzzle = require("../Extensions/Muzzle")
SCARMods[6].PotentialAttachments = Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
SCARMods[8].PotentialAttachments = MiscRail.PotentialAttachments

SCARMods[7] = {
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

SCARMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = SCARMods[5].PotentialAttachments,
}
SCARMods[10] = {
	Name = "Magazine",
	PotentialAttachments = { AttachmentProperties["HAMR Mod"] },
}

for _, potentialAttachment in SCARMods[8].PotentialAttachments do
	table.insert(SCARMods[7].PotentialAttachments, potentialAttachment)
end

return SCARMods