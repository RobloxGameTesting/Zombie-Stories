local parent = script.Parent.Parent
local PubTypes = require(parent.PubTypes)

return {
	dependencySet = nil,
	initialisedStack = {},
	initialisedStackSize = 0,
}