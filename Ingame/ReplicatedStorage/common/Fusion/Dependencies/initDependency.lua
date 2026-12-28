local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local sharedState = require(Package.Dependencies.sharedState)

local initialisedStack = sharedState.initialisedStack

local function initDependency(key)
	local initialisedStackSize = sharedState.initialisedStackSize

	for i, initialised in ipairs(initialisedStack) do
		if i > initialisedStackSize then
			return
		end

		initialised[key] = true
	end
end

return initDependency