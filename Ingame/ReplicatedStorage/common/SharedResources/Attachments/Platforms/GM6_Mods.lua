local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local GM6Mods = {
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
GM6Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
GM6Mods[2].PotentialAttachments = Sticker.PotentialAttachments
GM6Mods[3].PotentialAttachments = Sticker.PotentialAttachments

GM6Mods[4] = {
	Name = "Perk",
	PotentialAttachments = { AttachmentProperties.GM6_LightweightFrame },
}

local Optic = require("../Extensions/Optic")
GM6Mods[5].PotentialAttachments = Optic.PotentialAttachments

local Muzzle = require("../Extensions/Muzzle")
GM6Mods[6].PotentialAttachments = Muzzle.PotentialAttachments

local MiscRail = require("../Extensions/MiscRail")
GM6Mods[8].PotentialAttachments = MiscRail.PotentialAttachments

GM6Mods[7] = {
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

GM6Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = GM6Mods[5].PotentialAttachments,
}
GM6Mods[10] = {
	Name = "Magazine",
	PotentialAttachments = { AttachmentProperties["AM Hyper Ammo"] },
}

for _, potentialAttachment in GM6Mods[8].PotentialAttachments do
	table.insert(GM6Mods[7].PotentialAttachments, potentialAttachment)
end

return GM6Mods