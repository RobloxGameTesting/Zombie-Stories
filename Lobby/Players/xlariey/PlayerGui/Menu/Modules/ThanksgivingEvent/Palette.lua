local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local function gradient(color, color2): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(1, color2),
	})
end

local Menu = Theme.Menu

local Palette = {
	Panel = Menu.Panel,
	PanelDeep = Menu.PanelDeep,
	PanelShade = Menu.Shade,
	PanelInset = Menu.PanelInset,
	HeaderBand = Menu.PanelDeep,
	Border = Menu.Border,
	ButtonGradient = Menu.ButtonGradient,
	Accent = Menu.Accent,
	AccentSoft = Menu.AccentSoft,
	AccentCyan = Menu.AccentCyan,
	Positive = Menu.Positive,
	HeaderText = Menu.Text,
	Muted = Menu.TextMuted,
	TabBorder = Menu.BorderUnselected,

	SelectedTabFill = gradient(Color3.fromRGB(106, 74, 30), Color3.fromRGB(46, 32, 16)),
	InsufficientStroke = Menu.BorderUnselected,
	Insufficient = Theme.Colors.InsufficientFunds,
	ZText = Theme.Colors.ZBucksTitle,
	ZStroke = Theme.Colors.ZBucksGreen,
	Error = Theme.Colors.CloseButton,
	Gold = Color3.fromRGB(255, 208, 138),
	ScrollThumb = Menu.Border,

	ClaimedStroke = Color3.fromRGB(78, 139, 87),
}

Palette.DisabledButton = {
	ButtonGradient = Palette.ButtonGradient,
	InsufficientStroke = Palette.InsufficientStroke,
	Muted = Palette.Muted,
}
Palette.ClaimedButton = {
	ButtonGradient = Palette.ButtonGradient,
	InsufficientStroke = Palette.ClaimedStroke,
	Muted = Palette.Positive,
}

return Palette