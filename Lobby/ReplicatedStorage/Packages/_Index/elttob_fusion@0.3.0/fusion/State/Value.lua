-- 4 of 4 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local change = require(Package.Graph.change)

local isSimilar = require(Package.Utility.isSimilar)
local never = require(Package.Utility.never)
local nicknames = require(Package.Utility.nicknames)

local class = {}
class.type = "State"
class.kind = "Value"
class.timeliness = "lazy"
class.dependencySet = table.freeze({})

local METATABLE = table.freeze({ __index = class })

local function Value(scope, initialValue)
	local createdAt = os.clock()
	if initialValue == nil and (typeof(scope) ~= "table" or scope[1] == nil and next(scope) ~= nil) then
		External.logError("scopeMissing", nil, "Value", "myScope:Value(initialValue)")
	end
	local self = setmetatable({
		createdAt = createdAt,
		dependentSet = {},
		lastChange = os.clock(),
		scope = scope,
		validity = "valid",
		_EXTREMELY_DANGEROUS_usedAsValue = initialValue,
	}, METATABLE)

	local function destroy()
		self.scope = nil
	end
	self.oldestTask = destroy
	nicknames[self.oldestTask] = "Value"
	table.insert(scope, destroy)
	return self
end

function class:get(_self)
	External.logError("stateGetWasRemoved")
	return never()
end

function class:set(newValue)
	local oldValue = self._EXTREMELY_DANGEROUS_usedAsValue
	if not isSimilar(oldValue, newValue) then
		self._EXTREMELY_DANGEROUS_usedAsValue = newValue
		change(self)
	end
	return newValue
end

function class:_evaluate(): boolean
	return true
end

table.freeze(class)
return Value