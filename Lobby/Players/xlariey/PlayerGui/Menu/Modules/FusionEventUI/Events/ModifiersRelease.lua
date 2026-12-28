local ModifiersRelease = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scope = Fusion.scoped(Fusion)

local function fn(...)
	return scope:New(...)
end
local children = scope.Children
local onEvent = scope.OnEvent
local onChange = scope.OnChange
local out = scope.Out
local ref = scope.Ref
local function _(...)
	return scope:Value(...)
end
local observer = scope.Observer
local function _(p)
	return scope:Computed(p)
end
local forPairs = scope.ForPairs
local use = scope.use
local peek = scope.peek

local EventSection = require("../EventSection")
local EventTemplates = require("../EventTemplates")
local UIStyles = require("../UIStyles")

local modifiersRelease = {
	Name = "Modifiers Release",
	Description = "Celebrate the release of the new Modifiers system with exclusive weapon skins!",
	EndTimestamp = 1760335140,
	ThumbnailImage = "rbxassetid://90839977076868",

	PurchaseableItems = {
		{
			ItemId = "1302",
			Type = "Purchaseable",
		},
		{
			ItemId = "2136",
			Type = "Purchaseable",
		},
	},

	RewardItems = {
		{
			ItemId = "2135",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward1",
			Title = "Modifier Novice",
			Requirement = "Complete 3 matches of any story on any difficulty with a modifier.",
			RequiredCount = 3,
		},

		{
			RewardType = "FreeCrate",
			RewardCrateType = "Primary",
			RewardAmount = 1,
			Type = "Reward",
			RewardId = "Reward2",
			Title = "No Primary Pro",
			Requirement = "Complete 2 matches of any story on Hard or Nightmare difficulty with No Primary modifier.",
			RequiredCount = 2,
		},

		{
			ItemId = "1300",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward3",
			Title = "Modifier Master",
			Requirement = "Complete 5 matches of any story on Hard or Nightmare difficulty with any two modifiers",
			RequiredCount = 5,
		},

		{
			ItemId = "1301",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward4",
			Title = "Modifier Hell",
			Requirement = "Complete any story on Hard or Nightmare difficulty with Triple Zombies, Bullet Sponge Zombies, and Usain Bolt Zombies.",
			RequiredCount = 1,
		},

		{
			RewardType = "ZBucks",
			RewardAmount = 1000,
			Type = "Reward",
			RewardId = "Reward5",
			Title = "Melee Only Legend",
			Requirement = "Complete any story on Hard or Nightmare difficulty with Melee Only.",
			RequiredCount = 1,
		},

		{
			ItemId = "3063",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward6",
			Title = "28 Hours Later",
			Requirement = "Complete ZB:O CH1 2 Days Later on Nightmare difficulty with Triple Zombies, No Downs, Fast Zombies, Take More Damage, Slower Players, Melee Only, No Sliding, and Aggressive Zombies.",
			RequiredCount = 1,
		},

		{
			ItemId = "2137",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward7",
			Title = "No Rest For The Wicked",
			Requirement = "Complete Wild Holiday on Hard difficulty with Super Quick Attack Zombies, Faster Players, Fast Zombies, Secondary Only, Headshot only, 1 Down, Tanky Zombies, Triple Zombies, and Everything One-Shots.",
			RequiredCount = 1,
		},

		{
			ItemId = "1304",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward8",
			Title = "One-Armed Wolf",
			Requirement = "Complete Area 51 on Hard difficulty with Higher Exploding Zombies, Aggressive Zombies, Quick Attack Zombies, Slow Players, Slow Zombies, No Primaries, One Down, Tanky Zombies, Double Zombies, and Players Take More Damage.",
			RequiredCount = 1,
		},

		{
			ItemId = "1305",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward9",
			Title = "TAU-5//NECROCIDE",
			Requirement = "Beat Base Hawk Hard with Lesser EXPLD Zombs, Triple Zs, One Down, Usain Bolt Zs, Quick ATK Zs, Tanky Zs, Players Take More DMG, Aggressive Zs, SONIC Movement, Guns Blazing, and Stone Cold.",
			RequiredCount = 1,
		},

		{
			ItemId = "2139",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward10",
			Title = "PSI-8//BLINDSIDED",
			Requirement = "Beat Findings Hard with Triple Zs, One Down, EXPLD Zs, Fragile Zs, Slow Zs, Agg. Zs, Quick ATK Zs, Breakdance Zs, Half Blind, Bad Shot, Slow Guns, Slow Players, No Ability.",
			RequiredCount = 1,
		},

		{
			ItemId = "1306",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward11",
			Title = "Hitless Despair",
			Requirement = "Beat Underground Hard with Extra Zs(50% more), Exploding Zs, Slow Zs, Super Quick ATK Zs, Aggressive Zs, Bulletsponge Zs, Sonic Movement, No Downs, This Thing is broken, Everything One Shots, and Bad Shot",
			RequiredCount = 1,
		},

		{
			ItemId = "2142",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward12",
			Title = "Knights of Ascension",
			Requirement = "Beat Zombie Tower Hard with Triple Zs, Exploding Zs, Fast Zs, Quick ATK Zs, Aggressive Zs, Bullet Sponge Zs, Breakdancing Zs, Faster Players, Fast Guns, One Down, and Everything One Shots.",
			RequiredCount = 1,
		},

		{
			ItemId = "3104",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward13",
			Title = "How Did We Get Here? [EPILEPSY WARNING]",
			Requirement = "Again? // send help a witch threw a poison III pot at me 2 minutes ago I aint losing this world",
			RequiredCount = 1,
		},

		{
			ItemId = "1308",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward15",
			Title = "Spire Rush [Lasts 2 Days]",
			Requirement = "Beat Zombie Tower Hard with Triple Zs, Higher Exploding Zs, Fragile Zs, Slow Zs, Sonic Movement, Stone Cold Killer, and Guns Blazing",
			RequiredCount = 1,
		},

		{
			ItemId = "1312",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward16",
			Title = "Eye of the Beholder",
			Requirement = "Beat No More Hard with SCIONS, Double Zs, Higher Exploding Zs, Bullet Sponge, HS Only, Usain Zs, Ev. One Shots, Slow Guns, BadShot, Wallhacks, SuperQuick Zs, Sonic Moves, Aggressive Zs, No Ability, and No Downs.",
			RequiredCount = 1,
		},

		{
			ItemId = "1315",
			RewardType = "Item",
			Type = "Reward",
			RewardId = "Reward17",
			Title = "Imperfect Visage",
			Requirement = "Beat Underground Hard [SOLO ONLY] with The Professional, Extra Zs, HS Only, Breakdance Zs, Fast Zs, Fragile Zs, Super Quick ATK Zs, No Downs, Take Quintuple DMG, Fast Guns, No Ability, Faster Players, Bad Shot, Lesser Exploding Zs, Aggressive Zs",
			RequiredCount = 1,
		},
	},
}

function ModifiersRelease.CreateContent()
	return fn("Frame")({
		Name = "ModifiersReleaseContent",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,

		[children] = {
			fn("UIListLayout")({
				Name = "EventLayout",
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, 20),
			}),

			EventSection.CreateSection({
				Name = "EventHeader",
				SectionType = "Header",
				LayoutOrder = 1,
				ShowHeader = true,
				Title = modifiersRelease.Name,
				HeaderContent = EventTemplates.CreateCountdownTimer({
					EndTimestamp = modifiersRelease.EndTimestamp,
				}),
				Content = fn("Frame")({
					Name = "HeaderContent",
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = 1,

					[children] = {
						fn("UIListLayout")({
							SortOrder = Enum.SortOrder.LayoutOrder,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Top,
							Padding = UDim.new(0, 20),
						}),

						EventTemplates.CreateThumbnailItem({
							Name = "EventThumbnail",
							Image = modifiersRelease.ThumbnailImage,
						}, 1),

						EventTemplates.CreateContentItem({
							Name = "EventDescription",
							Title = "Welcome to the Modifiers Release Event!",
							Text = modifiersRelease.Description
								.. "\n\nExplore new gameplay possibilities with modifiers while earning exclusive weapon skins. Some skins can be purchased directly, while others must be earned through gameplay challenges.",
							Height = 150,
							TextHeight = 100,
							ShowBackground = true,
						}, 3),
					},
				}),
			}),

			EventSection.CreateSection({
				Name = "ShopItems",
				SectionType = "Shop",
				LayoutOrder = 2,
				ShowHeader = true,
				Title = "Purchase Exclusive Skins",
				Items = modifiersRelease.PurchaseableItems,
			}),

			EventSection.CreateSection({
				Name = "RewardItems",
				SectionType = "Rewards",
				LayoutOrder = 3,
				ShowHeader = true,
				Title = "Earn Through Challenges",
				Items = modifiersRelease.RewardItems,
			}),
		},
	})
end

function ModifiersRelease.GetEventInfo()
	return {
		Name = modifiersRelease.Name,
		Description = modifiersRelease.Description,
		IsActive = true,
	}
end

return ModifiersRelease