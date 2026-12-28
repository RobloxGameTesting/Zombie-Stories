-- 2 of 2 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local merge = require(Package.Utility.merge)
local scopePool = require(Package.Memory.scopePool)

local function deriveScopeImpl(existing, methods, ...)
	local metatable = getmetatable(existing)
	if methods ~= nil then
		metatable = table.clone(metatable)
		metatable.__index = merge(
			true,
			{},
			metatable.__index,
			merge(
				false,
				{},
				methods,
				...
			)
		)
	end
	return setmetatable(scopePool.reuseAny() or {}, metatable)
end

return deriveScopeImpl