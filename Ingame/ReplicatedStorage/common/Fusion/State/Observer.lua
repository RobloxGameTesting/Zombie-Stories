local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local Types = require(Package.Types)
local initDependency = require(Package.Dependencies.initDependency)

local class = {}
local v = { __index = class }

local stateSet = {}

function class:update(): boolean
	for _, callback in pairs(self._changeListeners) do
		task.spawn(callback)
	end
	return false
end

function class:onChange(changeListener)
	local key = {}

	self._numChangeListeners += 1
	self._changeListeners[key] = changeListener

	stateSet[self] = true

	local done = false
	return function()
		if done then
			return
		end
		done = true
		self._changeListeners[key] = nil
		self._numChangeListeners -= 1

		if self._numChangeListeners == 0 then
			stateSet[self] = nil
		end
	end
end

local function Observer(p)
	local self = setmetatable({
		type = "State",
		kind = "Observer",
		dependencySet = { [p] = true },
		dependentSet = {},
		_changeListeners = {},
		_numChangeListeners = 0,
	}, v)

	initDependency(self)

	p.dependentSet[self] = true

	return self
end

return Observer