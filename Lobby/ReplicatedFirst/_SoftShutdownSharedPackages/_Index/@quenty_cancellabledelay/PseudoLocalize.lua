local PseudoLocalize = {}

function PseudoLocalize.pseudoLocalize(text)
	local PSEUDO_CHARACTER_MAP = PseudoLocalize.PSEUDO_CHARACTER_MAP
	local text2 = ""
	local flag = false

	for k, last in utf8.graphemes(text) do
		local text3 = text:sub(k, last)
		if text3 == "{" or text3 == "[" then
			flag = true
			text2 ..= text3
		elseif text3 == "}" or text3 == "]" then
			flag = false
			text2 ..= text3
		elseif not flag and PSEUDO_CHARACTER_MAP[text3] then
			text2 ..= PSEUDO_CHARACTER_MAP[text3]
		else
			text2 ..= text3
		end
	end

	return text2
end

function PseudoLocalize.addToLocalizationTable(object, value: string?, value2: string?)
	local key = value or "qlp-pls"
	local v = value2 or "en"

	local entries = object:GetEntries()
	for _, entry in pairs(entries) do
		if not entry.Values[key] then
			local value3 = entry.Values[v]
			if value3 then
				entry.Values[key] = PseudoLocalize.pseudoLocalize(value3)
			else
				warn(("[PseudoLocalize.addToLocalizationTable] - No entry in key %q for locale %q"):format(entry.Key, v))
			end
		end
	end

	object:SetEntries(entries)
end

PseudoLocalize.PSEUDO_CHARACTER_MAP = {
	a = "á",
	b = "β",
	c = "ç",
	d = "δ",
	e = "è",
	f = "ƒ",
	g = "ϱ",
	h = "λ",
	i = "ï",
	j = "J",
	k = "ƙ",
	l = "ℓ",
	m = "₥",
	n = "ñ",
	o = "ô",
	p = "ƥ",
	q = "9",
	r = "ř",
	s = "ƨ",
	t = "ƭ",
	u = "ú",
	v = "Ʋ",
	w = "ω",
	x = "ж",
	y = "¥",
	z = "ƺ",
	A = "Â",
	B = "ß",
	C = "Ç",
	D = "Ð",
	E = "É",
	F = "F",
	G = "G",
	H = "H",
	I = "Ì",
	J = "J",
	K = "K",
	L = "£",
	M = "M",
	N = "N",
	O = "Ó",
	P = "Þ",
	Q = "Q",
	R = "R",
	S = "§",
	T = "T",
	U = "Û",
	V = "V",
	W = "W",
	X = "X",
	Y = "Ý",
	Z = "Z",
}

return PseudoLocalize