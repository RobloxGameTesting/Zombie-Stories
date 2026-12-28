local NumberFormatting = {}
local CurrencyFormat = require(game.ReplicatedStorage.common.ZS_Framework.UI.CurrencyFormat)

NumberFormatting.Commas = CurrencyFormat.Commas

function NumberFormatting.ZBucks(p)
	return NumberFormatting.Commas(p) .. " Z$"
end

NumberFormatting.RobuxSymbol = CurrencyFormat.RobuxSymbol
NumberFormatting.Robux = CurrencyFormat.Robux
NumberFormatting.RobuxPending = CurrencyFormat.RobuxPending
NumberFormatting.NormalizeRobuxText = CurrencyFormat.NormalizeRobuxText

function NumberFormatting.NormalizeZBucksText(value)
	if type(value) == "number" then
		return NumberFormatting.ZBucks(value)
	end

	local text = tostring(value)
	local result = string.match(text, "^%s*(-?[%d,]+)%s+Z%$%s*$")
	if result then
		return NumberFormatting.ZBucks(result)
	end
	return text
end

return NumberFormatting