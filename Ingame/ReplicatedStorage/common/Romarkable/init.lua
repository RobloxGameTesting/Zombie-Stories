local Romarkable = {}

local inlineType = {
	Text = 0,
	Ref = 1,
}

local modifierType = {
	Bold = 0,
	Italic = 1,
	ItalicBold = 2,
	Strike = 3,
	Code = 4,
	Red = 5,
}

local function sanitize(text)
	return string.gsub(
		string.gsub(string.gsub(string.gsub(string.gsub(text, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"), '"', "&quot;"),
		"'",
		"&apos;"
	)
end

local keys = {
	["`"] = modifierType.Code,
	["~"] = modifierType.Strike,
	["~~"] = modifierType.Strike,
	["*"] = modifierType.Italic,
	_ = modifierType.Italic,
	["**"] = modifierType.Bold,
	__ = modifierType.Bold,
	___ = modifierType.ItalicBold,
	["***"] = modifierType.ItalicBold,
	["||"] = modifierType.Red,
}

local dict = {
	[modifierType.Bold] = { '<font color="#e3df6d"><b>', "</b></font>" },
	[modifierType.Italic] = { '<font color="#b0ffdb"><i>', "</i></font>" },
	[modifierType.ItalicBold] = { '<font color="#e3df6d"><b><i>', "</i></b></font>" },
	[modifierType.Strike] = { "<s>", "</s>" },
	[modifierType.Code] = { '<font face="RobotoMono">', "</font>" },
	[modifierType.Red] = { '<font color="#fa7878"><b>', "</b></font>" },
}

local function richText(text): string
	text = sanitize(text)

	local list = {}
	local i = 0

	local v = 0
	while true do
		local match, match2 = string.match(text, "([%*_~`|]+)(%S[^\n]-)%1", v)
		if match then
			local start, finish = string.find(text, match .. match2 .. match, v, true)
			local key = keys[match]
			local entry = dict[key]

			i += 1
			list[i] = string.sub(text, v, start - 1)

			v = finish + 1

			if entry then
				i += 1
				list[i] = entry[1] .. match2 .. entry[2]
			else
				i += 1
				list[i] = match2
			end
		else
			i += 1
			list[i] = string.sub(text, v)
			break
		end
	end

	return table.concat(list)
end

local blockType = {
	None = 0,
	Paragraph = 1,
	Heading = 2,
	Code = 3,
	List = 4,
	Ruler = 5,
	Quote = 6,
	Image = 7,
}

local rulerSet = {
	[blockType.None] = true,
	[blockType.Paragraph] = true,
	[blockType.Code] = true,
	[blockType.List] = true,
	[blockType.Quote] = true,
}

local function cleanup(text) -- 1 equivalent call inferred from this helper
	return string.gsub(text, "\t", "    ")
end

local function getTextWithIndentation(part) -- 1 equivalent call inferred from this helper
	local match, match2 = string.match(part, "^%s*()(.*)")
	return match2, math.floor(match / 2)
end

local function blockLines(text) -- 1 equivalent call inferred from this helper
	local code = blockType.None
	local parts = string.split(text, "\n")
	local i = 0

	local function it()
		i += 1
		local part = parts[i]
		if not part then
			return
		end

		if code == blockType.Code then
			if string.match(part, "^```") then
				code = blockType.None
			end
			return blockType.Code, part
		end

		if string.match(part, "^%s*$") then
			return blockType.None, ""
		end

		if string.match(part, "^%-%-%-+") or string.match(part, "^===+") then
			return blockType.Ruler, ""
		end

		if string.match(part, "^%s*!%[%w-|?[%dx]*,? ?%d*%%?%]%(.-%)") then
			return blockType.Image, part
		end

		if string.match(part, "^#") then
			return blockType.Heading, part
		end

		if string.match(part, "^%s*```") then
			code = blockType.Code
			return code, part
		end

		if string.match(part, "^%s*>") then
			return blockType.Quote, part
		end

		if
			string.match(part, "^%s*%-%s+")
			or string.match(part, "^%s*%*%s+")
			or string.match(part, "^%s*[%u%d]+%.%s+")
			or string.match(part, "^%s*%+%s+")
		then
			return blockType.List, part
		end

		return blockType.Paragraph, part
	end
	return it
end

local function textBlocks(text) -- 1 equivalent call inferred from this helper
	local it = blockLines(text) -- inferred equivalent call
	local lastRuler, text2 = it()
	return function()
		local ruler, v = it()
		if ruler == blockType.Ruler and lastRuler == blockType.Paragraph then
			local previousText = text2
			lastRuler, text2 = it()
			return
				blockType.Heading,
				string.rep("#", if string.sub(text2, 1, 1) == "=" then 2 else 1) .. " " .. previousText
		end
		local list = { text2 }
		while rulerSet[ruler] and ruler == lastRuler do
			table.insert(list, v)
			ruler, v = it()
		end
		local previousRuler = lastRuler
		local text = table.concat(list, "\n")
		lastRuler = ruler
		text2 = v
		return previousRuler, text
	end
end

local function blocks(text, callback) -- 1 equivalent call inferred from this helper
	local fn = textBlocks(text) -- inferred equivalent call
	local function it()
		local v, text = fn()
		if v == blockType.None then
			return it()
		end
		local v2 = {}
		if v then
			if v == blockType.Paragraph then
				v2.Text = callback(text)
			elseif v == blockType.Image then
				local title = string.match(text, "^!%[(%w-)|?[%dx]*,? ?%d*%%?%]")
				local id = string.match(text, "%((.-)%)$")
				v2.Title = title or "Unknown"
				v2.ID = id or "6266306999"

				local match, match2 = string.match(text, "^%s*!%[%w-|(%d+)x(%d+)%]*")
				local number = tonumber(match)
				local number2 = tonumber(match2)
				v2.Resolution = { X = number and number or 1024, Y = number2 and number2 or 1024 }
				v2.AspectRatio = (number and number or 1) / (number2 and number2 or 1)

				local scale = string.match(text, "^%s*!%[%w-|?[%dx]*, (%d+)%%")
				scale = (tonumber(scale) or 100) / 100
				v2.Scale = scale
			elseif v == blockType.Heading then
				local match, match2 = string.match(text, "^#+()%s*(.*)")
				v2.Level, v2.Text = match - 1, callback(match2)
			elseif v == blockType.Code then
				v2.Syntax, v2.Code = string.match(text, "^```(.-)\n(.*)\n```$")
			elseif v == blockType.List then
				local parts = string.split(text, "\n")
				for i, part in ipairs(parts) do
					local text2, level = getTextWithIndentation(part) -- inferred equivalent call
					local symbol, match = string.match(text2, "^(.-)%s+(.*)")
					parts[i] = {
						Level = level,
						Text = callback(match),
						Symbol = symbol,
					}
				end
				v2.Lines = parts
			elseif v == blockType.Quote then
				local parts = string.split(text, "\n")
				for i = 1, #parts do
					parts[i] = string.match(parts[i], "^%s*>%s*(.*)")
				end
				local rawText = table.concat(parts, "\n")
				local iterator = blocks(rawText, callback)
				v2.RawText = rawText
				v2.Iterator = iterator
			end
		end
		return v, v2
	end
	return it
end

local function parseDocument(text, p)
	return blocks(cleanup(text), p or richText) -- inferred equivalent call
end

Romarkable.sanitize = sanitize
Romarkable.parse = parseDocument
Romarkable.BlockType = blockType
Romarkable.InlineType = inlineType
Romarkable.ModifierType = modifierType

return Romarkable