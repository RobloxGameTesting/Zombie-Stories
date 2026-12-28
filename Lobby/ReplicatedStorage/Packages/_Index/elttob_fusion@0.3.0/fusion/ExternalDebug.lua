-- 4 of 4 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent
local Types = require(Package.Types)

local currentProvider

local Debugger = {}

function Debugger.setDebugger(newProvider)
	local oldProvider = currentProvider
	if oldProvider ~= nil then
		oldProvider.stopDebugging()
	end
	currentProvider = newProvider
	if newProvider ~= nil then
		newProvider.startDebugging()
	end
	return oldProvider
end

function Debugger.trackScope(scope)
	if currentProvider == nil then
		return
	end
	currentProvider.trackScope(scope)
end

function Debugger.untrackScope(scope)
	if currentProvider == nil then
		return
	end
	currentProvider.trackScope(scope)
end

return Debugger