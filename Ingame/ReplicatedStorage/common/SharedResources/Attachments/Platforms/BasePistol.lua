local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local BasePistol = {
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
BasePistol[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
BasePistol[2].PotentialAttachments = Sticker.PotentialAttachments
BasePistol[3].PotentialAttachments = Sticker.PotentialAttachments

BasePistol[4] = {
	Name = "Perk",
	PotentialAttachments = { AttachmentProperties.AP },
}

BasePistol[5] = {
	Name = "Optic",
	PotentialAttachments = { AttachmentProperties["Mini Red Dot"] },
}

BasePistol[6] = {
	Name = "Muzzle",
	PotentialAttachments = {
		AttachmentProperties["Light Suppressor"],
		AttachmentProperties["Osprey Suppressor"],
		AttachmentProperties["Pistol Muzzle Brake"],
		AttachmentProperties["Pistol Compensator"],
	},
}

BasePistol[7] = {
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

BasePistol[8] = {
	Name = "Misc Rail",
	PotentialAttachments = {
		AttachmentProperties["Green Laser"],

		AttachmentProperties["Small Flashlight"],
	},
}

BasePistol[9] = {
	Name = "Top Rail",
	PotentialAttachments = BasePistol[5].PotentialAttachments,
}

BasePistol[10] = {
	Name = "Pistol Rail",
	PotentialAttachments = { AttachmentProperties["Small Flashlight"] },
}

for _, potentialAttachment in BasePistol[8].PotentialAttachments do
	table.insert(BasePistol[7].PotentialAttachments, potentialAttachment)
end

return BasePistol