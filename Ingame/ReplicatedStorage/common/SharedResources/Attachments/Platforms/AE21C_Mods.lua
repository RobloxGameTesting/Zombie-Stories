local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local AE21CMods = {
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
AE21CMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
AE21CMods[2].PotentialAttachments = Sticker.PotentialAttachments
AE21CMods[3].PotentialAttachments = Sticker.PotentialAttachments

AE21CMods[4] = {
	Name = "Perk",
	PotentialAttachments = { AttachmentProperties.AE21C_Overload },
}

local Optic = require("../Extensions/Optic")
AE21CMods[5].PotentialAttachments = Optic.PotentialAttachments

AE21CMods[7] = {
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
AE21CMods[8].PotentialAttachments = MiscRail.PotentialAttachments

AE21CMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = AE21CMods[5].PotentialAttachments,
}

for _, potentialAttachment in AE21CMods[8].PotentialAttachments do
	table.insert(AE21CMods[7].PotentialAttachments, potentialAttachment)
end

return AE21CMods