-- 4 of 4 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local change = require(Package.Graph.change)

local nicknames = require(Package.Utility.nicknames)

local class = {
	type = "State",
	kind = "ExternalTime",
	timeliness = "lazy",
	dependencySet = table.freeze({}),
	_EXTREMELY_DANGEROUS_usedAsValue = External.lastUpdateStep(),
}
local METATABLE = table.freeze({ __index = class })

local allTimers = {}

local function ExternalTime(scope)
	local createdAt = os.clock()
	local self = setmetatable({
		createdAt = createdAt,
		dependentSet = {},
		lastChange = nil,
		scope = scope,
		validity = "invalid",
	}, METATABLE)

	local function destroy()
		self.scope = nil
		local index = table.find(allTimers, self)
		if index ~= nil then
			table.remove(allTimers, index)
		end
	end
	self.oldestTask = destroy
	nicknames[self.oldestTask] = "ExternalTime"
	table.insert(scope, destroy)
	table.insert(allTimers, self)
	return self
end

function class:_evaluate(): boolean
	return true
end

External.bindToUpdateStep(function(externalNow: number)
	class._EXTREMELY_DANGEROUS_usedAsValue = External.lastUpdateStep()
	for _, timer in allTimers do
		change(timer)
	end
end)

return ExternalTime