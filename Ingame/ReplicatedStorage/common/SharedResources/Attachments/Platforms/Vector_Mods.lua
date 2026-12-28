local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local VectorMods = {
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
VectorMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
VectorMods[2].PotentialAttachments = Sticker.PotentialAttachments
VectorMods[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
VectorMods[4].PotentialAttachments = Perk.PotentialAttachments

local Optic = require("../Extensions/Optic")
VectorMods[5].PotentialAttachments = Optic.PotentialAttachments

local SMG_Muzzle = require("../Extensions/SMG_Muzzle")
VectorMods[6].PotentialAttachments = SMG_Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
VectorMods[8].PotentialAttachments = MiscRail.PotentialAttachments

VectorMods[7] = {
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

VectorMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = VectorMods[5].PotentialAttachments,
}
VectorMods[10] = {
	Name = "Magazine",
	PotentialAttachments = { AttachmentProperties["KV-45 Drum"] },
}

for _, potentialAttachment in VectorMods[8].PotentialAttachments do
	table.insert(VectorMods[7].PotentialAttachments, potentialAttachment)
end

return VectorMods