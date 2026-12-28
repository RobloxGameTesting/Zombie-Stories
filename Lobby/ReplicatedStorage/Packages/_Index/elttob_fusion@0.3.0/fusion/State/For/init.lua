-- 5 of 5 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local depend = require(Package.Graph.depend)

local peek = require(Package.State.peek)
local castToState = require(Package.State.castToState)
local ForTypes = require(Package.State.For.ForTypes)

local never = require(Package.Utility.never)
local nicknames = require(Package.Utility.nicknames)

local Disassembly = require(Package.State.For.Disassembly)

local class = {}
class.type = "State"
class.kind = "For"
class.timeliness = "lazy"

local METATABLE = table.freeze({ __index = class })

local function For(scope, inputTable, constructor)
	local createdAt = os.clock()
	local self = setmetatable({
		createdAt = createdAt,
		dependencySet = {},
		dependentSet = {},
		scope = scope,
		validity = "invalid",
		_EXTREMELY_DANGEROUS_usedAsValue = {},
		_disassembly = Disassembly(scope, inputTable, constructor),
	}, METATABLE)

	local function destroy()
		self.scope = nil
		for dependency in pairs(self.dependencySet) do
			dependency.dependentSet[self] = nil
		end
	end
	self.oldestTask = destroy
	nicknames[self.oldestTask] = "For"
	table.insert(scope, destroy)

	return self
end

function class:get()
	External.logError("stateGetWasRemoved")
	return never()
end

function class:_evaluate(): boolean
	if self.scope == nil then
		return false
	end
	local outerScope = self.scope

	depend(self, self._disassembly)
	table.clear(self._EXTREMELY_DANGEROUS_usedAsValue)
	self._disassembly:populate(function(maybeState)
		local state = castToState(maybeState)
		if state ~= nil then
			depend(self, state)
		end
		return peek(maybeState)
	end, self._EXTREMELY_DANGEROUS_usedAsValue)

	return true
end

table.freeze(class)
return For