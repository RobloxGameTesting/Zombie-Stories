local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local G17Mods = {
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
G17Mods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
G17Mods[2].PotentialAttachments = Sticker.PotentialAttachments
G17Mods[3].PotentialAttachments = Sticker.PotentialAttachments

G17Mods[4] = {
	Name = "Perk",
	PotentialAttachments = { AttachmentProperties.AP },
}

G17Mods[5] = {
	Name = "Optic",
	PotentialAttachments = { AttachmentProperties["Mini Red Dot"] },
}

G17Mods[6] = {
	Name = "Muzzle",
	PotentialAttachments = {
		AttachmentProperties["Light Suppressor"],
		AttachmentProperties["Osprey Suppressor"],
		AttachmentProperties["Pistol Muzzle Brake"],
		AttachmentProperties["Pistol Compensator"],
	},
}

G17Mods[7] = {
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

G17Mods[8] = {
	Name = "Misc Rail",
	PotentialAttachments = {
		AttachmentProperties["Green Laser"],

		AttachmentProperties["Small Flashlight"],
	},
}

G17Mods[9] = {
	Name = "Top Rail",
	PotentialAttachments = G17Mods[5].PotentialAttachments,
}

G17Mods[10] = {
	Name = "Pistol Rail",
	PotentialAttachments = { AttachmentProperties["Small Flashlight"] },
}
G17Mods[11] = {
	Name = "Magazine",
	PotentialAttachments = {
		AttachmentProperties.G17_Var50,
		AttachmentProperties.G17_ExtendedMag,
	},
}

for _, potentialAttachment in G17Mods[8].PotentialAttachments do
	table.insert(G17Mods[7].PotentialAttachments, potentialAttachment)
end

return G17Mods