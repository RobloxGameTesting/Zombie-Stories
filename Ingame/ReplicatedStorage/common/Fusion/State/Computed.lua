local Package = script.Parent.Parent
local Types = require(Package.Types)
local captureDependencies = require(Package.Dependencies.captureDependencies)
local initDependency = require(Package.Dependencies.initDependency)
local useDependency = require(Package.Dependencies.useDependency)
local logErrorNonFatal = require(Package.Logging.logErrorNonFatal)
local logWarn = require(Package.Logging.logWarn)
local isSimilar = require(Package.Utility.isSimilar)
local needsDestruction = require(Package.Utility.needsDestruction)

local class = {}

local v = { __index = class }
local v2 = { __mode = "k" }

function class:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end
	return self._value
end

function class:update(): boolean
	for k in pairs(self.dependencySet) do
		k.dependentSet[self] = nil
	end

	self._oldDependencySet, self.dependencySet = self.dependencySet, self._oldDependencySet
	table.clear(self.dependencySet)

	local success, value, v = captureDependencies(self.dependencySet, self._processor)

	if success then
		if self._destructor == nil and needsDestruction(value) then
			logWarn("destructorNeededComputed")
		end

		if v ~= nil then
			logWarn("multiReturnComputed")
		end

		local _value = self._value
		local similar = isSimilar(_value, value)
		if self._destructor ~= nil then
			self._destructor(_value)
		end
		self._value = value

		for k in pairs(self.dependencySet) do
			k.dependentSet[self] = true
		end

		return not similar
	end

	logErrorNonFatal("computedCallbackError", value)

	self._oldDependencySet, self.dependencySet = self.dependencySet, self._oldDependencySet

	for k in pairs(self.dependencySet) do
		k.dependentSet[self] = true
	end

	return false
end

local function Computed(processor, destructor)
	local self = setmetatable({
		type = "State",
		kind = "Computed",
		dependencySet = {},

		dependentSet = setmetatable({}, v2),
		_oldDependencySet = {},
		_processor = processor,
		_destructor = destructor,
		_value = nil,
	}, v)

	initDependency(self)
	self:update()

	return self
end

return Computed