local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local ThompsonMods = {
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
ThompsonMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
ThompsonMods[2].PotentialAttachments = Sticker.PotentialAttachments
ThompsonMods[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
ThompsonMods[4].PotentialAttachments = Perk.PotentialAttachments

local Optic = require("../Extensions/Optic")
ThompsonMods[5].PotentialAttachments = Optic.PotentialAttachments

local SMG_Muzzle = require("../Extensions/SMG_Muzzle")
ThompsonMods[6].PotentialAttachments = SMG_Muzzle.PotentialAttachments

ThompsonMods[7] = {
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

local MiscRail = require("../Extensions/MiscRail")
ThompsonMods[8].PotentialAttachments = MiscRail.PotentialAttachments

ThompsonMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = ThompsonMods[5].PotentialAttachments,
}
ThompsonMods[10] = {
	Name = "Magazine",
	PotentialAttachments = { AttachmentProperties["150 Round Drum"] },
}

for _, potentialAttachment in ThompsonMods[8].PotentialAttachments do
	table.insert(ThompsonMods[7].PotentialAttachments, potentialAttachment)
end

return ThompsonMods