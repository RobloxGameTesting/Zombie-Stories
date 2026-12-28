local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local FNXMods = {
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
FNXMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
FNXMods[2].PotentialAttachments = Sticker.PotentialAttachments
FNXMods[3].PotentialAttachments = Sticker.PotentialAttachments

FNXMods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.AP,
		AttachmentProperties.FNX9_Piercer,
	},
}

FNXMods[5] = {
	Name = "Optic",
	PotentialAttachments = { AttachmentProperties["Mini Red Dot"] },
}

FNXMods[6] = {
	Name = "Muzzle",
	PotentialAttachments = {
		AttachmentProperties["Light Suppressor"],
		AttachmentProperties["Osprey Suppressor"],
		AttachmentProperties["Pistol Muzzle Brake"],
		AttachmentProperties["Pistol Compensator"],
	},
}

FNXMods[7] = {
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

FNXMods[8] = {
	Name = "Misc Rail",
	PotentialAttachments = {
		AttachmentProperties["Green Laser"],

		AttachmentProperties["Small Flashlight"],
	},
}

FNXMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = FNXMods[5].PotentialAttachments,
}

FNXMods[10] = {
	Name = "Pistol Rail",
	PotentialAttachments = { AttachmentProperties["Small Flashlight"] },
}

for _, potentialAttachment in FNXMods[8].PotentialAttachments do
	table.insert(FNXMods[7].PotentialAttachments, potentialAttachment)
end

return FNXMods