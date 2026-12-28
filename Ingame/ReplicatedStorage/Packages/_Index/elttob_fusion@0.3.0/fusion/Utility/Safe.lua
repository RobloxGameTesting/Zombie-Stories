-- 2 of 2 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent

local function Safe(callbacks)
	local _, value = xpcall(callbacks.try, callbacks.fallback)
	return value
end

return Safe