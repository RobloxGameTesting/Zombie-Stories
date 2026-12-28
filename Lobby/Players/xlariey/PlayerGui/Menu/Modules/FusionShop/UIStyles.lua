local Theme = require(
	game:GetService("ReplicatedStorage")
		:WaitForChild("common")
		:WaitForChild("ZS_Framework")
		:WaitForChild("UI")
		:WaitForChild("Theme")
)

local UIStyles = {}

UIStyles.Colors = Theme.Colors
UIStyles.Fonts = Theme.Fonts
UIStyles.FontSizes = Theme.FontSizes
UIStyles.Spacing = Theme.Spacing
UIStyles.Transparency = Theme.Transparency

UIStyles.Images = {
	FrameBack = "rbxassetid://2851925780",
	FrameFill = "rbxassetid://2851927369",
	ButtonBack = "rbxassetid://2851926732",
	ButtonFill = "rbxassetid://2851928361",
	InfoBack = "rbxassetid://2851926146",
	ZBucksIcon = "rbxassetid://6946649101",
}

UIStyles.SliceSettings = {
	Frame = {
		SliceCenter = Rect.new(15, 15, 15, 15),
		SliceScale = 1,
	},

	Button = {
		SliceCenter = Rect.new(10, 10, 10, 10),
		SliceScale = 1,
	},

	Fill = {
		SliceCenter = Rect.new(7, 7, 7, 7),
		SliceScale = 1,
	},

	FillLarge = {
		SliceCenter = Rect.new(10, 10, 10, 10),
		SliceScale = 1,
	},
}

UIStyles.BorderRadius = {
	Small = 0,
	Medium = 0,
	Large = 0,
	ExtraLarge = 0,
}

return UIStyles