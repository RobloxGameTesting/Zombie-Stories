-- 1 of 1 functions is the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and takes its names from there

local function xtypeof(x)
	local typeString = typeof(x)

	if typeString == "table" and typeof(x.type) == "string" then
		return x.type
	end

	return typeString
end

return xtypeof