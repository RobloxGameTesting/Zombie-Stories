-- 2 of 2 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local ExternalDebug = require(Package.ExternalDebug)
local merge = require(Package.Utility.merge)
local scopePool = require(Package.Memory.scopePool)

local function scoped(...)
	local scope = setmetatable(
		scopePool.reuseAny() or {},
		{ __index = merge(false, {}, ...) }
	)

	ExternalDebug.trackScope(scope)
	return scope
end

return scoped