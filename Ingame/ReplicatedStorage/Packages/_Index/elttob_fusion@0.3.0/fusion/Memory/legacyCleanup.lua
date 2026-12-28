-- 2 of 2 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)
local doCleanup = require(Package.Memory.doCleanup)

local function legacyCleanup(value)
	External.logWarn("cleanupWasRenamed")
	return doCleanup(value)
end

return legacyCleanup