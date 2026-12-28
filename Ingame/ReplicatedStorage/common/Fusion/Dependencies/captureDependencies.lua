local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local parseError = require(Package.Logging.parseError)
local sharedState = require(Package.Dependencies.sharedState)

local initialisedStack = sharedState.initialisedStack
local maxInitialisedStackSize = 0

local function captureDependencies(dependencySet, callback, ...)
	local sharedStateDependencySet = sharedState.dependencySet
	sharedState.dependencySet = dependencySet

	sharedState.initialisedStackSize += 1
	local initialisedStackSize = sharedState.initialisedStackSize

	if initialisedStackSize > maxInitialisedStackSize then
		local initialised = {}
		initialisedStack[initialisedStackSize] = initialised
		maxInitialisedStackSize = initialisedStackSize
	else
		local initialised = initialisedStack[initialisedStackSize]
		table.clear(initialised)
	end

	local list = table.pack(xpcall(callback, parseError, ...))

	sharedState.dependencySet = sharedStateDependencySet
	sharedState.initialisedStackSize -= 1

	return table.unpack(list, 1, list.n)
end

return captureDependencies