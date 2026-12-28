-- 4 of 4 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local poisonScope = require(Package.Memory.poisonScope)
local ExternalDebug = require(Package.ExternalDebug)

local pool = {}
local poolSize = 0

local ScopePool = {}

function ScopePool.giveIfEmpty(scope)
	if next(scope) == nil then
		ExternalDebug.untrackScope(scope)

		poisonScope(scope, "previously passed to the internal scope pool, which indicates a Fusion bug.")

		return nil
	end
	return scope
end

function ScopePool.clearAndGive(scope)
	ExternalDebug.untrackScope(scope)
	table.clear(scope)

	poisonScope(scope, "previously passed to the internal scope pool, which indicates a Fusion bug.")
end
function ScopePool.reuseAny()
	if poolSize == 0 then
		return nil
	end
	local scope = pool[poolSize]
	poolSize -= 1
	return scope
end

return ScopePool