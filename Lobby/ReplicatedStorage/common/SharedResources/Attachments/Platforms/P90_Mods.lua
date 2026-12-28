local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local P90Mods = {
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
		Name = "Barrel",
		PotentialAttachments = {},
	},
	[7] = {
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
P90Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
P90Mods[2].PotentialAttachments = Sticker.PotentialAttachments
P90Mods[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
P90Mods[4].PotentialAttachments = Perk.PotentialAttachments

local Optic = require("../Extensions/Optic")
P90Mods[5].PotentialAttachments = Optic.PotentialAttachments

local SMG_Muzzle = require("../Extensions/SMG_Muzzle")
P90Mods[7].PotentialAttachments = SMG_Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
P90Mods[8].PotentialAttachments = MiscRail.PotentialAttachments

P90Mods[10] = {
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

P90Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = P90Mods[5].PotentialAttachments,
}

P90Mods[6] = {
	Name = "Barrel",
	PotentialAttachments = { AttachmentProperties["P90 Extended Barrel"] },
}

P90Mods[11] = {
	Name = "Handguard",
	PotentialAttachments = { AttachmentProperties["P90 Handguard"] },
}

for _, potentialAttachment in P90Mods[8].PotentialAttachments do
	table.insert(P90Mods[10].PotentialAttachments, potentialAttachment)
end

return P90Mods