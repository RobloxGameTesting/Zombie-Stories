-- 1 of 1 functions is the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and takes its names from there

local function isSimilar(value, value2): boolean
	local typeA = typeof(value)
	local isTable = typeA == "table"
	local isUserdata = typeA == "userdata"

	if not isTable and not isUserdata then
		return value == value2 or value ~= value and value2 ~= value2
	elseif typeA == typeof(value2) and (isUserdata or table.isfrozen(value) or getmetatable(value) ~= nil) then
		return value == value2
	end
	return false
end

return isSimilar