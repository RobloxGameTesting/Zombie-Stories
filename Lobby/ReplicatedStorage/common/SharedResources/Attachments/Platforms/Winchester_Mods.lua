local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local WinchesterMods = {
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
WinchesterMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
WinchesterMods[2].PotentialAttachments = Sticker.PotentialAttachments
WinchesterMods[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
WinchesterMods[4].PotentialAttachments = {
	AttachmentProperties.HP,
	AttachmentProperties.AP,
	AttachmentProperties.Winchester_CompoundShot,
}

local Optic = require("../Extensions/Optic")
WinchesterMods[5].PotentialAttachments = Optic.PotentialAttachments

local Muzzle = require("../Extensions/Muzzle")
WinchesterMods[6].PotentialAttachments = Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
WinchesterMods[8].PotentialAttachments = MiscRail.PotentialAttachments

WinchesterMods[7] = {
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

WinchesterMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = WinchesterMods[5].PotentialAttachments,
}

for _, potentialAttachment in WinchesterMods[8].PotentialAttachments do
	table.insert(WinchesterMods[7].PotentialAttachments, potentialAttachment)
end

return WinchesterMods