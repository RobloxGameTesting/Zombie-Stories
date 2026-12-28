local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemData = require("@game/ReplicatedStorage/common/ItemData")
local assets = require("@game/ReplicatedStorage/common/Assets/assets")

return {
	ZBucks = {
		Image = "rbxassetid://123456789",
		LayoutOrder = 1,

		Tier1 = {
			Image = "rbxassetid://4936288857",
			Amount = 500,
		},
		Tier2 = {
			Image = "rbxassetid://4936350857",
			Amount = 1000,
		},
		Tier3 = {
			Image = "rbxassetid://4936401476",
			Amount = 3000,
		},
	},

	ClassXP = {
		LayoutOrder = 2,
		Assault = {
			Image = "rbxassetid://4458718282",
			Text = "XP",
			TextOffset = -0.1,
		},
		Support = {
			Image = "rbxassetid://2706886028",
			Text = "XP",
			TextOffset = -0.1,
		},
		Sniper = {
			Image = "rbxassetid://4458692655",
			Text = "XP",
			TextOffset = -0.1,
		},
		Medic = {
			Image = "rbxassetid://2706886795",
			Text = "XP",
			TextOffset = -0.1,
		},
	},

	SP = {
		Image = assets.Images.SkillTree.skillPointIcon,
		LayoutOrder = 4,
	},

	Candy = {
		Image = "rbxassetid://128463603579793",
		Glyph = "Candy",
		Text = "Candy",
		TextOffset = -0.1,
		LayoutOrder = 5,
	},

	Crate = {
		LayoutOrder = 3,
		Primary = {
			Image = ItemData.LootBoxes.Primary.ImageId,
			Text = "Primary",
			TextRotation = -5,
			TextOffset = -0.2,
		},
		Secondary = {
			Image = ItemData.LootBoxes.Secondary.ImageId,
			Text = "Secondary",
			TextRotation = -5,
			TextOffset = -0.2,
		},
		Melee = {
			Image = ItemData.LootBoxes.Melee.ImageId,
			Text = "Melee",
			TextRotation = -5,
			TextOffset = -0.2,
		},
		Arcade = {
			Image = ItemData.LootBoxes.Arcade.ImageId,
			Text = "Arcade",
			TextRotation = -5,
			TextOffset = -0.2,
		},
		MythicalPrimary = {
			Image = ItemData.LootBoxes.MythicalPrimary.ImageId,
			Text = "Primary",
			TextRotation = -5,
			TextOffset = -0.2,
		},
		MythicalSecondary = {
			Image = ItemData.LootBoxes.MythicalSecondary.ImageId,
			Text = "Secondary",
			TextRotation = -5,
			TextOffset = -0.2,
		},
		MythicalMelee = {
			Image = ItemData.LootBoxes.MythicalMelee.ImageId,
			Text = "Melee",
			TextRotation = -5,
			TextOffset = -0.2,
		},
	},
}