-- 2 of 2 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local External = require(Package.External)

local function merge(overwrite: boolean, into, ...)
	local fromTables = { ... }
	if #fromTables < 1 then
		return into
	end
	for _, fromTable in fromTables do
		for key, value in fromTable do
			if into[key] == nil then
				into[key] = value
			elseif not overwrite then
				External.logError("mergeConflict", nil, tostring(key))
			end
		end
	end
	return into
end

return merge