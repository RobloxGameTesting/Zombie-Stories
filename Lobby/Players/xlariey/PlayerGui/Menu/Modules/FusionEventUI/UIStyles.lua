local Theme = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("common")
		:WaitForChild("ZS_Framework")
		:WaitForChild("UI")
		:WaitForChild("Theme")
)

local UIStyles = {}

UIStyles.Colors = {
	TextHeader = Theme.Colors.TextHeader,
	TextPrimary = Theme.Colors.TextPrimary,
	TextSecondary = Theme.Colors.TextMuted,
	TextDisabled = Color3.fromRGB(100, 100, 100),
	TextEventDescription = Color3.fromRGB(240, 240, 240),

	FrameFill = Theme.Colors.FrameFill,
	ItemCard = Color3.fromRGB(49, 49, 49),
	HeaderBackground = Theme.Colors.HeaderBackground,
	SectionContent = Color3.fromRGB(120, 120, 120),
	SectionContentBorder = Color3.fromRGB(60, 60, 60),

	ButtonPrimary = Color3.fromRGB(255, 150, 3),
	ButtonSecondary = Theme.Colors.CloseButton,
	ButtonPurchase = Color3.fromRGB(76, 175, 80),
	ButtonDisabled = Color3.fromRGB(100, 100, 100),

	ItemBorderGray = Color3.fromRGB(70, 70, 70),
	ScrollBar = Color3.fromRGB(81, 81, 81),

	EventAccent = Color3.fromRGB(140, 0, 255),
	RewardCompleted = Color3.fromRGB(55, 255, 0),
	RewardPending = Color3.fromRGB(255, 191, 101),
	RewardLocked = Color3.fromRGB(255, 82, 82),

	Rarity = {
		Common = Color3.fromRGB(157, 157, 157),
		Uncommon = Color3.fromRGB(30, 255, 0),
		Rare = Color3.fromRGB(0, 112, 221),
		Epic = Color3.fromRGB(163, 53, 238),
		Legendary = Color3.fromRGB(255, 128, 0),
		Unique = Color3.fromRGB(255, 215, 0),
	},

	ZBucks = Theme.Colors.ZBucksTitle,
	ZBucksPrice = Color3.fromRGB(255, 191, 101),
	RobuxPrice = Color3.fromRGB(0, 162, 255),

	StatusSuccess = Color3.fromRGB(55, 255, 0),
	StatusWarning = Color3.fromRGB(255, 191, 101),
	StatusError = Color3.fromRGB(255, 82, 82),
}

UIStyles.Fonts = Theme.Fonts

UIStyles.Images = {
	FrameFill = "rbxassetid://2851927369",
	ButtonFill = "rbxassetid://2851928361",
	ButtonOutline = "rbxassetid://2851926732",
	ZBucksIcon = "rbxassetid://6518814993",
	ClockIcon = "rbxassetid://6031068421",
	CheckmarkIcon = "rbxassetid://6031068420",
	LockIcon = "rbxassetid://6031068422",
	RewardIcon = "rbxassetid://6031068421",
	ProgressIcon = "rbxassetid://6031068423",
	EventThumbnail = "rbxassetid://6518814993",
}

UIStyles.SliceSettings = {
	Button = { SliceCenter = Rect.new(10, 10, 10, 10) },
	Frame = { SliceCenter = Rect.new(10, 10, 10, 10) },
	Fill = { SliceCenter = Rect.new(7, 7, 7, 7) },
}

UIStyles.Animations = Theme.Animations

UIStyles.Layout = {
	Padding = {
		Small = 5,
		Medium = 10,
		Large = 20,
	},

	CornerRadius = {
		Small = UDim.new(0, 4),
		Medium = UDim.new(0, 8),
		Large = UDim.new(0, 12),
	},

	BorderThickness = {
		Thin = 1,
		Medium = 2,
		Thick = 4,
	},
}

UIStyles.ZIndex = Theme.ZIndex

return UIStyles