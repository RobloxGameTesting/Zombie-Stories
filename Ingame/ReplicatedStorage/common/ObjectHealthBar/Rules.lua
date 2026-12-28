local Rules = { DEFAULT_DISTANCE = 40 }
local dict = { damaged = "Damaged", always = "Always", proximity = "Proximity" }

function Rules.normalizeMode(text)
	local v = type(text) == "string" and dict[string.lower(text)]
	return v or "Damaged", text ~= nil and not v
end

function Rules.isValid(value, value2): boolean
	return type(value) == "number"
		and math.abs(value) < math.huge
		and type(value2) == "number"
		and value2 > 0
		and value2 < math.huge
end

function Rules.isShown(kind, value: number, value2, p): boolean
	if not Rules.isValid(value, value2) or value <= 0 then
		return false
	end
	kind = Rules.normalizeMode(kind)
	return kind == "Always" or kind == "Proximity" and p == true or kind == "Damaged" and value < value2
end

function Rules.fill(value, value2): number
	return if Rules.isValid(value, value2) then math.clamp(value / value2, 0, 1) else 0
end

function Rules.resolveName(value, p)
	return if type(value) == "string" and value ~= "" then value else p
end

return Rules