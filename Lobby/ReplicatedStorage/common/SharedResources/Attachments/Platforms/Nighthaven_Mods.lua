local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local NighthavenMods = {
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
	[13] = {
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
NighthavenMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
NighthavenMods[2].PotentialAttachments = Sticker.PotentialAttachments
NighthavenMods[3].PotentialAttachments = Sticker.PotentialAttachments

local Perk = require("../Extensions/Perk")
NighthavenMods[13].PotentialAttachments = Perk.PotentialAttachments

local Optic = require("../Extensions/Optic")
NighthavenMods[5].PotentialAttachments = Optic.PotentialAttachments

NighthavenMods[7] = {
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
NighthavenMods[8].PotentialAttachments = MiscRail.PotentialAttachments

NighthavenMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = NighthavenMods[5].PotentialAttachments,
}
NighthavenMods[10] = {
	Name = "Magazine",
	PotentialAttachments = {
		AttachmentProperties["Nighthaven 9mm Conv"],
		AttachmentProperties["Nighthaven .50 GI Conv"],
	},
}

NighthavenMods[11] = {
	Name = "Handguard",
	PotentialAttachments = {
		AttachmentProperties["Nighthaven Long Handguard"],
		AttachmentProperties["Nighthaven Integrated Suppressor Kit"],
	},
}

NighthavenMods[12] = {
	Name = "Stock",
	PotentialAttachments = {
		AttachmentProperties["Hera CQC Stock"],
		AttachmentProperties["TCM Badger Stock"],
		AttachmentProperties["No Stock"],
	},
}

for _, potentialAttachment in NighthavenMods[8].PotentialAttachments do
	table.insert(NighthavenMods[7].PotentialAttachments, potentialAttachment)
end

return NighthavenMods