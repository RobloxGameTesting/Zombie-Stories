-- 6 of 6 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)

local checkLifetime = require(Package.Memory.checkLifetime)

local depend = require(Package.Graph.depend)
local change = require(Package.Graph.change)

local peek = require(Package.State.peek)

local nicknames = require(Package.Utility.nicknames)

local class = {}
class.type = "State"
class.kind = "Stopwatch"
class.timeliness = "lazy"

local METATABLE = table.freeze({ __index = class })

local function Stopwatch(scope, timer)
	local createdAt = os.clock()
	local self = setmetatable({
		awake = true,
		createdAt = createdAt,
		dependencySet = {},
		dependentSet = {},
		lastChange = nil,
		scope = scope,
		validity = "invalid",
		_EXTREMELY_DANGEROUS_usedAsValue = 0,
		_measureTimeSince = 0,
		_playing = false,
		_timer = timer,
	}, METATABLE)

	local function destroy()
		self.scope = nil
	end
	self.oldestTask = destroy
	nicknames[self.oldestTask] = "Stopwatch"
	table.insert(scope, destroy)

	checkLifetime.bOutlivesA(
		scope,
		self.oldestTask,
		timer.scope,
		timer.oldestTask,
		checkLifetime.formatters.parameter,
		"timer"
	)
	depend(self, timer)
	return self
end

function class:zero()
	local newTimepoint = peek(self._timer)
	if newTimepoint ~= self._measureTimeSince then
		self._measureTimeSince = newTimepoint
		self._EXTREMELY_DANGEROUS_usedAsValue = 0
		change(self)
	end
end

function class:pause()
	if self._playing == true then
		self._playing = false
		change(self)
	end
end

function class:unpause()
	if self._playing == false then
		self._playing = true
		self._measureTimeSince = peek(self._timer) - self._EXTREMELY_DANGEROUS_usedAsValue
		change(self)
	end
end

function class:_evaluate(): boolean
	if self._playing then
		depend(self, self._timer)
		local currentTime = peek(self._timer)
		local oldValue = self._EXTREMELY_DANGEROUS_usedAsValue
		local newValue = currentTime - self._measureTimeSince
		self._EXTREMELY_DANGEROUS_usedAsValue = newValue
		return oldValue ~= newValue
	end
	return false
end

table.freeze(class)
return Stopwatch