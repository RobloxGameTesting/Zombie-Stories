local CandyCounterModel = {}

CandyCounterModel.Icon = "rbxassetid://128463603579793"
CandyCounterModel.Colors = {
	White = { 255, 255, 255 },
	Muted = { 200, 205, 215 },
	Candy = { 255, 138, 30 },
	Purple = { 217, 168, 255 },
	Positive = { 152, 255, 161 },
	Gold = { 255, 184, 84 },
	Flash = { 255, 230, 190 },
	Red = { 255, 93, 93 },
}

CandyCounterModel.CapReachedText = "Daily cap reached"
CandyCounterModel.RunCapReachedText = "Run cap reached"

CandyCounterModel.Landing = {
	PunchScale = 1.25,
	PunchTime = 0.12,
	RingTime = 0.25,
	FlashTime = 0.12,
	PlusWindow = 1,
	PlusFade = 0.25,
	InFlightTimeout = 1,
}

CandyCounterModel.Sizes = {
	Desktop = {
		Icon = 93,
		Text = 57,
		Height = 57,
		Gap = 6,
		Glyph = 22,
		Bonus = 20,
		Plus = 24,
		SoloGap = 8,
	},
	Phone = {
		Icon = 31,
		Text = 19,
		Height = 19,
		Gap = 2,
		Glyph = 11,
		Bonus = 10,
		Plus = 11,
		SoloGap = 6,
	},
}
function CandyCounterModel.IsPhone(a: boolean, b: boolean): boolean
	return a and not b
end
function CandyCounterModel.GetSizes(flag: boolean)
	return if flag then CandyCounterModel.Sizes.Phone else CandyCounterModel.Sizes.Desktop
end

CandyCounterModel.FullWidth = {
	HeightShare = 0.45,
	GapShare = 0.04,
	TypicalCount = "42",
}
CandyCounterModel.RingReference = 153.3
CandyCounterModel.PhoneRingReference = 49.8
CandyCounterModel.CompactBelow = 100
CandyCounterModel.PhoneMin = {
	Glyph = 11,
	Bonus = 10,
	Plus = 11,
	SoloGap = 6,
}
local keys = { "Glyph", "Bonus", "Plus", "SoloGap" }
CandyCounterModel.MinText = 8
CandyCounterModel.MaxTextSize = 100

CandyCounterModel.RingImageInset = 0

CandyCounterModel.IconArtInset = 17 / 420
CandyCounterModel.IconArtWidth = 193 / 210
CandyCounterModel.IconArtHeight = 43 / 70
CandyCounterModel.IconArtTop = 27 / 140

function CandyCounterModel.VisibleRing(p: number, p2: number)
	local product = p2 * CandyCounterModel.RingImageInset
	return p + product, p + p2 - product
end

local function round(x: number): number -- 10 equivalent calls inferred from this helper
	return math.floor(x + 0.5)
end

function CandyCounterModel.EmWidth(text: string)
	local sum = 0
	for i = 1, #text do
		sum += CandyCounterModel.GlyphWidths[string.sub(text, i, i)] or 0.6
	end
	return sum
end

local function liveFitLayout(state, p: number, flag: boolean, p2: number)
	local fullWidth = CandyCounterModel.FullWidth
	state.Width = round(p * (1 - 2 * CandyCounterModel.RingImageInset)) -- inferred equivalent call
	state.Gap = math.max(2, round(state.Width * fullWidth.GapShare)) -- inferred equivalent call
	local ratio = CandyCounterModel.IconArtWidth / CandyCounterModel.IconArtHeight
	local clamped = math.max(p2, 0.01)
	local ratio2 = (state.Width - state.Gap) / (ratio + clamped)
	local product = state.Width * fullWidth.HeightShare
	local clamped2 = math.max(1, round(math.min(ratio2, product))) -- inferred equivalent call
	state.Height = clamped2
	state.Text = clamped2
	state.Icon = math.max(1, round(clamped2 / CandyCounterModel.IconArtHeight)) -- inferred equivalent call
	state.IconPad = round(state.Icon * CandyCounterModel.IconArtInset) -- inferred equivalent call
	state.IconX = -state.IconPad
	state.ArtWidth = state.Icon - 2 * state.IconPad
	state.CountX = state.ArtWidth + state.Gap
	local countWidth = math.max(1, round(clamped * clamped2)) -- inferred equivalent call

	state.CountWidth = math.min(countWidth, math.max(1, state.Width - state.CountX))
	if ratio2 <= product + 1e-6 then
		state.CountWidth = math.max(1, state.Width - state.CountX)
	end
	state.Compact = flag and p < CandyCounterModel.CompactBelow
	return state
end

function CandyCounterModel.SizesFor(value: number?, flag: boolean, value2: string?, value3: number?)
	local value4 = if type(value) == "number" and value > 0 then value else nil

	local v = value4 or (if flag then CandyCounterModel.PhoneRingReference else CandyCounterModel.RingReference)

	local ratio = v / CandyCounterModel.RingReference
	local desktop = CandyCounterModel.Sizes.Desktop
	local state = {}
	for _, key in keys do
		state[key] = round(desktop[key] * ratio) -- inferred equivalent call
	end
	if flag then
		for k, value5 in CandyCounterModel.PhoneMin do
			state[k] = math.max(state[k], value5)
		end
	end
	local text = if type(value2) == "string" and value2 ~= "" then value2 else CandyCounterModel.FullWidth.TypicalCount
	local v2 = if type(value3) == "number" and value3 > 0 then value3 else CandyCounterModel.EmWidth(text)
	return liveFitLayout(state, v, flag, v2)
end

local function shortForm(p: number, p2: number, p3: string): string
	local v = p // (p2 // 10)
	if v < 100 and v % 10 ~= 0 then
		return string.format("%d.%d%s", v // 10, v % 10, p3)
	end
	return string.format("%d%s", p // p2, p3)
end

function CandyCounterModel.FitTextSize(data, value: number?)
	local text = data.Text
	local countWidth = data.CountWidth or data.Width - data.ArtWidth - data.Gap
	if type(value) ~= "number" or countWidth >= value or value <= 0 then
		return text
	end
	return math.max(math.min(CandyCounterModel.MinText, text), math.floor(text * countWidth / value))
end

CandyCounterModel.GlyphWidths = {
	["0"] = 0.57,
	["1"] = 0.35,
	["2"] = 0.5,
	["3"] = 0.51,
	["4"] = 0.59,
	["5"] = 0.51,
	["6"] = 0.55,
	["7"] = 0.53,
	["8"] = 0.56,
	["9"] = 0.55,
	[","] = 0.25,
	["."] = 0.25,
	K = 0.64,
	M = 0.78,
}
function CandyCounterModel.EstimateTextWidth(text: string, p: number)
	return CandyCounterModel.EmWidth(text) * p
end

function CandyCounterModel.ContentSpan(p, p2: number)
	return 0, p.CountX + p2
end

function CandyCounterModel.TextScaleFor(p: number)
	if p <= CandyCounterModel.MaxTextSize then
		return p, 1
	end
	return CandyCounterModel.MaxTextSize, p / CandyCounterModel.MaxTextSize
end

function CandyCounterModel.FormatCount(p: number?, flag: boolean?)
	local clamped = math.max(0, math.floor(tonumber(p) or 0))
	if flag and clamped >= 1_000_000 then
		return shortForm(clamped, 1_000_000, "M")
	elseif flag and clamped >= 1000 then
		return shortForm(clamped, 1000, "K")
	end
	local text = tostring(clamped)
	local text2 = string.reverse((string.gsub(string.reverse(text), "(%d%d%d)", "%1,")))
	return (string.gsub(text2, "^,", ""))
end

function CandyCounterModel.LandingFor(ringFrom: number)
	return {
		RingFrom = ringFrom,
		RingTo = round(ringFrom * 1.625), -- inferred equivalent call
		RingThickness = math.max(2, round(ringFrom * 3 / 32)), -- inferred equivalent call
	}
end

function CandyCounterModel.SquadPosition(flag: boolean)
	return if flag then { 0.01, 0, 0.8, -92 } else { 0.01, 0, 0.6, -7 }
end
function CandyCounterModel.SoloPosition(flag: boolean, p: number?, p2: number?, p3: number?)
	local v = p2 or CandyCounterModel.GetSizes(flag).SoloGap
	local v2, result = 0.01, 0
	if p3 then
		v2 = 0
		result = round(p3) -- inferred equivalent call
	end
	if p then
		local v3 = if flag then math.floor(p - v) else math.ceil(p - v)
		return { v2, result, 0, v3 }
	end

	return { 0.01, 0, 0.84, -v }
end

function CandyCounterModel.SelectState(data): string
	if not data.Loaded then
		return "Loading"
	elseif data.Locked then
		return "Locked"
	elseif (data.Bonus or 0) > 0 then
		return "Owned"
	elseif data.Total <= 0 then
		return "Empty"
	end
	return "Default"
end
function CandyCounterModel.StateStyle(kind: string)
	local color = CandyCounterModel.Colors.White
	if kind == "Empty" or kind == "Loading" then
		color = CandyCounterModel.Colors.Muted
	end
	return {
		Color = color,
		IconTransparency = if kind == "Loading" or kind == "Empty" then 0.3 else 0,
	}
end
function CandyCounterModel.IsLocked(value: number?, value2: number?): boolean
	return type(value) == "number" and type(value2) == "number" and value2 > 0 and value2 <= value
end

function CandyCounterModel.CapText(value: number?, value2: number?, value3: number?, value4: number?)
	if CandyCounterModel.IsLocked(value, value2) then
		return CandyCounterModel.CapReachedText
	elseif CandyCounterModel.IsLocked(value3, value4) then
		return CandyCounterModel.RunCapReachedText
	end
	return nil
end
function CandyCounterModel.BonusText(value: number?): string
	return string.format("+%d%%", math.floor((value or 0) * 100 + 0.5))
end

function CandyCounterModel.ClampInFlight(a: number?, b: number?): number
	return math.clamp(math.floor(tonumber(a) or 0), 0, math.max(0, math.floor(tonumber(b) or 0)))
end

function CandyCounterModel.DisplayTotal(p: number?, p2: number?, p3: number?): number
	local clamped = math.max(0, math.floor(tonumber(p) or 0))
	local difference = clamped - CandyCounterModel.ClampInFlight(p2, clamped)
	return math.min(clamped, math.max(difference, math.floor(tonumber(p3) or 0)))
end
function CandyCounterModel.PlusText(p: number?): string
	return string.format("+%d", math.max(0, math.floor(tonumber(p) or 0)))
end

function CandyCounterModel.AccumulatePlus(p: number?, p2: number?, p3: number, p4: number): number
	if p and p2 and p3 - p2 <= CandyCounterModel.Landing.PlusWindow then
		return p + p4
	end
	return p4
end

CandyCounterModel.CountUp = { Rate = 10, MinTime = 0.15, MaxTime = 1 }

function CandyCounterModel.CountDuration(value: number?): number
	local clamped = math.max(0, value or 0)
	return math.clamp(
		clamped / CandyCounterModel.CountUp.Rate,
		CandyCounterModel.CountUp.MinTime,
		CandyCounterModel.CountUp.MaxTime
	)
end

return CandyCounterModel