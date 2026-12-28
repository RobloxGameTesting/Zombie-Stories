local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local RugerMods = {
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
RugerMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
RugerMods[2].PotentialAttachments = Sticker.PotentialAttachments
RugerMods[3].PotentialAttachments = Sticker.PotentialAttachments

RugerMods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.AP,
		AttachmentProperties.HP,
	},
}

local Optic = require("../Extensions/Optic")
RugerMods[5].PotentialAttachments = Optic.PotentialAttachments

local Muzzle = require("../Extensions/Muzzle")
RugerMods[6].PotentialAttachments = Muzzle.PotentialAttachments

RugerMods[7] = {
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
RugerMods[8].PotentialAttachments = MiscRail.PotentialAttachments

RugerMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = RugerMods[5].PotentialAttachments,
}
RugerMods[10] = {
	Name = "Magazine",
	PotentialAttachments = {
		AttachmentProperties["Ruger_180 Conv"],
		AttachmentProperties.Ruger_Ratshot,
	},
}
for _, potentialAttachment in RugerMods[8].PotentialAttachments do
	table.insert(RugerMods[7].PotentialAttachments, potentialAttachment)
end

return RugerMods