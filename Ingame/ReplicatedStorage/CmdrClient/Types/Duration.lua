-- 4 of 5 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: the main chunk

local Util = require("../Shared/Util")

local unitTable = {
	Years = 31556926,
	Months = 2629744,
	Weeks = 604800,
	Days = 86400,
	Hours = 3600,
	Minutes = 60,
	Seconds = 1,
}

local keys = {}
for key, _ in pairs(unitTable) do
	table.insert(keys, key)
end
local unitFinder = Util.MakeFuzzyFinder(keys)

local function stringToSecondDuration(stringDuration)
	if stringDuration == nil or stringDuration == "" then
		return nil
	end

	local durationNum = tonumber(stringDuration)
	if durationNum and durationNum == 0 then
		return 0, 0, true
	end

	local endOnlyString = stringDuration:gsub("-?%d+%a+", "")
	local endNumber = endOnlyString:match("-?%d+")
	if endNumber then
		return nil, tonumber(endNumber), true
	end
	local seconds
	local rawNum
	for rawComponent in stringDuration:gmatch("-?%d+%a+") do
		local rawUnit
		rawNum, rawUnit = rawComponent:match("(-?%d+)(%a+)")
		local unitNames = unitFinder(rawUnit)

		if #unitNames == 0 then
			return nil, tonumber(rawNum)
		end
		if seconds == nil then seconds = 0 end

		seconds += (rawUnit:lower() == "m" and 60 or unitTable[unitNames[1]]) * tonumber(rawNum)
	end

	if seconds == nil then
		return nil
	end
	return seconds, tonumber(rawNum)
end

local function mapUnits(units, rawText, lastNumber, subStart)
	subStart = subStart or 1
	local returnTable = {}
	for i, unit in pairs(units) do
		if lastNumber == 1 then
			returnTable[i] = rawText .. unit:sub(subStart, #unit - 1)
		else
			returnTable[i] = rawText .. unit:sub(subStart)
		end
	end
	return returnTable
end

local durationType = {
	Transform = function(stringDuration)
		return stringDuration, stringToSecondDuration(stringDuration)
	end,

	Validate = function(_, p): boolean
		return p ~= nil
	end,

	Autocomplete = function(rawText, duration, lastNumber, isUnitMissing, matchedUnits)
		local returnTable = {}
		if isUnitMissing or matchedUnits then
			local unitsTable = isUnitMissing == true and unitFinder("") or matchedUnits
			if isUnitMissing == true then
				returnTable = mapUnits(unitsTable, rawText, lastNumber)
			else
				returnTable = mapUnits(unitsTable, rawText, rawText:match("^.*(%a+)$"):len() + 1)
			end
		elseif duration ~= nil then
			local endingUnit = rawText:match("^.*-?%d+(%a+)%s?$")

			local fuzzyUnits = unitFinder(endingUnit)

			returnTable = mapUnits(fuzzyUnits, rawText, lastNumber, #endingUnit + 1)

			table.sort(returnTable)
		end
		return returnTable
	end,

	Parse = function(_, p)
		return p
	end,
}

return function(registry)
	registry:RegisterType("duration", durationType)
	registry:RegisterType("durations", Util.MakeListableType(durationType))
end