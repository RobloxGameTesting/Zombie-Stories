local fromHex = Color3.fromHex
local colors = {
	Crimson = fromHex("6A121C"),
	Wine = fromHex("3A0C14"),
	Evergreen = fromHex("122C20"),
	Night = fromHex("0E2132"),
	Frost = fromHex("F2FBFF"),
	Ice = fromHex("8FE7FF"),
	Snow = fromHex("FFFFFF"),
	Gold = fromHex("FFB854"),
	Cane = fromHex("C8202C"),
	Locked = fromHex("5E86A0"),
	Short = fromHex("FF5D5D"),
	Grey = fromHex("909090"),
	ZStroke = fromHex("71C276"),
	ZText = fromHex("96FF86"),
	Slot = fromHex("7DF9D3"),
	SlotText = fromHex("111111"),
	TileOwned = fromHex("6A3E10"),
	TileLocked = fromHex("060E18"),
	LinkNext = fromHex("B08A40"),
	LinkLocked = fromHex("52677C"),
	Bulbs = { fromHex("FF4B4B"), fromHex("FFD27A"), fromHex("66D86F"), fromHex("8FE7FF") },
}
local Theme = {
	Colors = colors,
	Gradients = {
		Banner = ColorSequence.new({
			ColorSequenceKeypoint.new(0, colors.Crimson),
			ColorSequenceKeypoint.new(0.32, colors.Wine),
			ColorSequenceKeypoint.new(0.66, colors.Evergreen),
			ColorSequenceKeypoint.new(1, colors.Night),
		}),
		Shop = ColorSequence.new(fromHex("362635"), fromHex("0A1828")),
		Branch_SleighRideBackground = ColorSequence.new(fromHex("8E1B1B")),
		Branch_GoldenHourBackground = ColorSequence.new(fromHex("C9A24A"), fromHex("FF8A3D")),
		Branch_RooftopEvacBackground = ColorSequence.new(fromHex("2F6B3A")),
		Snowflake = ColorSequence.new(fromHex("2E7FA6"), fromHex("123A5C")),
	},
	Images = {
		HeaderBanner = "",
		HeaderSnowCap = "",
		StringLights = "",
		FrameFrost = "",
		ShopBanner = "",
		ShopTileArt_2059 = "",
		ShopTileArt_1059 = "",
		ShopTileArt_1126 = "",
		ShopTileArt_1099 = "",
		ShopTileArt_1270 = "",
		ShopTileArt_4004 = "",
		ShopBackground = "",
		ChallengesBackground = "",
		ChallengesBanner = "",
		PathBackground = "",
		GateTile = "",
		StarTile = "",
		PopupBanner = "",
		SectionDivider = "",
		Ornament = "",
		SnowflakeIcon = "",
		Branch_SleighRideBackground = "",
		Branch_GoldenHourBackground = "",
		Branch_RooftopEvacBackground = "",
		EventCardArt = "rbxassetid://104972679504858",
	},
}

function Theme.ChallengePalette(data)
	return {
		Accent = data.Accent,
		Border = data.Border,
		Panel = data.Panel,
		PanelInset = data.PanelInset,
		PanelShade = data.Shade,
		Muted = data.TextMuted,
		InsufficientStroke = data.BorderUnselected,
		ButtonGradient = data.ButtonGradient,
		Ice = colors.Ice,
		Locked = colors.Locked,
	}
end

function Theme.Image(key)
	local image = Theme.Images[key]
	return if image and image ~= "" then image else nil
end

function Theme.SlotKey(kind: string, p)
	if kind == "Branch" then
		return "Branch_" .. p .. "Background"
	end
	if kind == "ShopTileArt" then
		return kind .. "_" .. p
	end
	return kind
end

return Theme