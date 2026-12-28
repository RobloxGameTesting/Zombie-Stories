local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local RevolverMods = {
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
RevolverMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
RevolverMods[2].PotentialAttachments = Sticker.PotentialAttachments
RevolverMods[3].PotentialAttachments = Sticker.PotentialAttachments

RevolverMods[4] = {
	Name = "Perk",
	PotentialAttachments = { AttachmentProperties["Swiftshoot Mod"] },
}

RevolverMods[5] = {
	Name = "Optic",
	PotentialAttachments = { AttachmentProperties["Mini Red Dot"] },
}

RevolverMods[6] = {
	Name = "Muzzle",
	PotentialAttachments = {
		AttachmentProperties["Light Suppressor"],
		AttachmentProperties["Osprey Suppressor"],
		AttachmentProperties["Pistol Muzzle Brake"],
		AttachmentProperties["Pistol Compensator"],
	},
}

RevolverMods[7] = {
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

RevolverMods[8] = {
	Name = "Misc Rail",
	PotentialAttachments = {
		AttachmentProperties["Green Laser"],

		AttachmentProperties["Small Flashlight"],
	},
}

RevolverMods[9] = {
	Name = "Top Rail",
	PotentialAttachments = RevolverMods[5].PotentialAttachments,
}

RevolverMods[10] = {
	Name = "Pistol Rail",
	PotentialAttachments = { AttachmentProperties["Small Flashlight"] },
}

for _, potentialAttachment in RevolverMods[8].PotentialAttachments do
	table.insert(RevolverMods[7].PotentialAttachments, potentialAttachment)
end

return RevolverMods