local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local RSHMods = {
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
}

local Charm = require("../Extensions/Charm")
RSHMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
RSHMods[2].PotentialAttachments = Sticker.PotentialAttachments
RSHMods[3].PotentialAttachments = Sticker.PotentialAttachments

RSHMods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.AP,
		AttachmentProperties.RSH_MoreMags,
	},
}

RSHMods[5] = {
	Name = "Optic",
	PotentialAttachments = { AttachmentProperties["Mini Red Dot"] },
}

RSHMods[6] = {
	Name = "Muzzle",
	PotentialAttachments = {
		AttachmentProperties["Light Suppressor"],
		AttachmentProperties["Osprey Suppressor"],
		AttachmentProperties["Pistol Muzzle Brake"],
		AttachmentProperties["Pistol Compensator"],
	},
}

RSHMods[7] = {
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

RSHMods[8] = {
	Name = "Misc Rail",
	PotentialAttachments = {
		AttachmentProperties["Green Laser"],

		AttachmentProperties["Small Flashlight"],
	},
}

RSHMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = RSHMods[5].PotentialAttachments,
}

RSHMods[10] = {
	Name = "Pistol Rail",
	PotentialAttachments = { AttachmentProperties["Small Flashlight"] },
}

for _, potentialAttachment in RSHMods[8].PotentialAttachments do
	table.insert(RSHMods[7].PotentialAttachments, potentialAttachment)
end

return RSHMods