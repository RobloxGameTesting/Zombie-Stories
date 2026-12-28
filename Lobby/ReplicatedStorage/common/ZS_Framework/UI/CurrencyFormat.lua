local CurrencyFormat = {}

CurrencyFormat.RobuxSymbol = utf8.char(57346)
CurrencyFormat.ZBucksSymbol = "Z$"

local function toNumber(text): number? -- 2 equivalent calls inferred from this helper
	if type(text) == "string" then
		local text2 = string.gsub(text, ",", "")
		return tonumber(text2)
	end
	return tonumber(text)
end

function CurrencyFormat.Commas(text)
	local number = toNumber(text) or 0 -- inferred equivalent call
	local flag = number < 0
	local text2 = tostring(math.floor(math.abs(number)))
	local text3 = string.reverse(text2)
	text3 = string.gsub(text3, "(%d%d%d)", "%1,")
	local text4 = string.reverse(text3)
	text4 = string.gsub(text4, "^,", "")
	return if flag then "-" .. text4 else text4
end

function CurrencyFormat.RobuxPending()
	return CurrencyFormat.RobuxSymbol .. " --"
end

function CurrencyFormat.Robux(text)
	if text == nil then
		return CurrencyFormat.RobuxPending()
	elseif toNumber(text) == nil then -- inferred equivalent call
		return string.upper(tostring(text))
	end

	return CurrencyFormat.RobuxSymbol .. " " .. CurrencyFormat.Commas(text)
end

function CurrencyFormat.NormalizeRobuxText(value)
	if type(value) == "number" then
		return CurrencyFormat.Robux(value)
	end

	local text = tostring(value)
	local text2 = string.upper(text)
	local text3 = string.match(text2, "^%s*R%$%s*(-?[%d,]+)%s*$")
		or string.match(text2, "^%s*(-?[%d,]+)%s+R%$%s*$")
		or string.match(text2, "^%s*(-?[%d,]+)%s+ROBUX%s*$")
	if text3 then
		return CurrencyFormat.Robux(text3)
	end
	return text2
end

return CurrencyFormat