-- 3 of 3 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local ExternalDebug = require(Package.ExternalDebug)
local deriveScopeImpl = require(Package.Memory.deriveScopeImpl)

local function innerScope(existing, ...)
	local new = deriveScopeImpl(existing, ...)
	table.insert(existing, new)
	table.insert(new, function()
		local index = table.find(existing, new)
		if index ~= nil then
			table.remove(existing, index)
		end
	end)

	ExternalDebug.trackScope(new)
	return new
end

return innerScope