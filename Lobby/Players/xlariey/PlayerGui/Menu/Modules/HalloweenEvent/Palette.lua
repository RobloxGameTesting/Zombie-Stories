local function gradient(color, color2): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(1, color2),
	})
end

return {
	Panel = Color3.fromRGB(34, 34, 58),
	PanelShade = gradient(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 150, 160)),
	PanelInset = Color3.fromRGB(16, 13, 30),
	HeaderBand = Color3.fromRGB(38, 36, 68),
	HeaderLine = Color3.fromRGB(183, 95, 255),
	HeaderLineTransparency = 0.55,
	Border = Color3.fromRGB(73, 71, 104),
	ButtonGradient = gradient(Color3.fromRGB(63, 58, 101), Color3.fromRGB(20, 18, 42)),
	Accent = Color3.fromRGB(255, 162, 31),
	SelectedTab = Color3.fromRGB(106, 62, 16),
	SelectedTabGradient = gradient(Color3.fromRGB(255, 255, 255), Color3.fromRGB(122, 122, 122)),
	Secondary = Color3.fromRGB(183, 95, 255),
	SecondaryText = Color3.fromRGB(227, 194, 255),
	HeaderText = Color3.fromRGB(243, 232, 255),
	Muted = Color3.fromRGB(201, 195, 216),
	TabBorder = Color3.fromRGB(140, 134, 166),
	CandyStroke = Color3.fromRGB(255, 154, 73),
	Insufficient = Color3.fromRGB(255, 93, 93),
	InsufficientStroke = Color3.fromRGB(144, 144, 144),

	SelectedTabFill = gradient(Color3.fromRGB(106, 62, 16), Color3.fromRGB(51, 32, 10)),
	Gold = Color3.fromRGB(255, 208, 138),
	LockedText = Color3.fromRGB(159, 153, 186),
	ZText = Color3.fromRGB(150, 255, 134),
	ZStroke = Color3.fromRGB(113, 194, 118),
	Error = Color3.fromRGB(255, 73, 73),
	Track = Color3.fromRGB(42, 37, 64),
	Placeholder = Color3.fromRGB(243, 232, 255),
	ScrollThumb = Color3.fromRGB(110, 106, 150),
	CapstoneLocked = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 31, 94)),
		ColorSequenceKeypoint.new(0.48, Color3.fromRGB(34, 34, 58)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(74, 42, 12)),
	}),
	CapstoneReached = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(74, 42, 120)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(106, 62, 16)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(138, 78, 14)),
	}),
	OutfitFrame = gradient(Color3.fromRGB(47, 50, 10), Color3.fromRGB(22, 24, 4)),
	GoldTag = gradient(Color3.fromRGB(255, 208, 138), Color3.fromRGB(255, 162, 31)),

	CandyButton = {
		Fill = Color3.fromRGB(255, 255, 255),
		Gradient = gradient(Color3.fromRGB(150, 72, 18), Color3.fromRGB(58, 28, 84)),
		Stroke = Color3.fromRGB(255, 154, 73),
	},
}