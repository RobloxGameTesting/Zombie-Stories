local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local HammerMods = {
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
HammerMods[4] = {
	Name = "Perk",
	PotentialAttachments = {
		AttachmentProperties.Hammer_LightweightCore,
		AttachmentProperties.Hammer_HeavyweightCore,
	},
}

local Charm = require("../Extensions/Charm")
HammerMods[1].PotentialAttachments = Charm.PotentialAttachments

local Sticker = require("../Extensions/Sticker")
HammerMods[2].PotentialAttachments = Sticker.PotentialAttachments
HammerMods[3].PotentialAttachments = Sticker.PotentialAttachments

return HammerMods