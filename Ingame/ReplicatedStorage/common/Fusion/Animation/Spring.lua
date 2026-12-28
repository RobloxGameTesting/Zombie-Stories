local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local Types = require(Package.Types)
local logError = require(Package.Logging.logError)
local logErrorNonFatal = require(Package.Logging.logErrorNonFatal)
local unpackType = require(Package.Animation.unpackType)
local SpringScheduler = require(Package.Animation.SpringScheduler)
local useDependency = require(Package.Dependencies.useDependency)
local initDependency = require(Package.Dependencies.initDependency)
local updateAll = require(Package.Dependencies.updateAll)
local xtypeof = require(Package.Utility.xtypeof)
local unwrap = require(Package.State.unwrap)

local class = {}

local v = { __index = class }
local v2 = { __mode = "k" }

function class:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end
	return self._currentValue
end

function class:setPosition(currentValue)
	local typeName = typeof(currentValue)
	if typeName ~= self._currentType then
		logError("springTypeMismatch", nil, typeName, self._currentType)
	end

	self._springPositions = unpackType(currentValue, typeName)
	self._currentValue = currentValue
	SpringScheduler.add(self)
	updateAll(self)
end

function class:setVelocity(value)
	local typeName = typeof(value)
	if typeName ~= self._currentType then
		logError("springTypeMismatch", nil, typeName, self._currentType)
	end

	self._springVelocities = unpackType(value, typeName)
	SpringScheduler.add(self)
end

function class:addVelocity(value)
	local typeName = typeof(value)
	if typeName ~= self._currentType then
		logError("springTypeMismatch", nil, typeName, self._currentType)
	end

	local list = unpackType(value, typeName)
	for i, item in ipairs(list) do
		self._springVelocities[i] += item
	end
	SpringScheduler.add(self)
end

function class:update(): boolean
	local goalValue = self._goalState:get(false)

	if goalValue == self._goalValue then
		local currentDamping = unwrap(self._damping)
		if typeof(currentDamping) ~= "number" then
			logErrorNonFatal("mistypedSpringDamping", nil, typeof(currentDamping))
		elseif currentDamping < 0 then
			logErrorNonFatal("invalidSpringDamping", nil, currentDamping)
		else
			self._currentDamping = currentDamping
		end

		local currentSpeed = unwrap(self._speed)
		if typeof(currentSpeed) ~= "number" then
			logErrorNonFatal("mistypedSpringSpeed", nil, typeof(currentSpeed))
		elseif currentSpeed < 0 then
			logErrorNonFatal("invalidSpringSpeed", nil, currentSpeed)
		else
			self._currentSpeed = currentSpeed
		end

		return false
	end

	self._goalValue = goalValue

	local currentType = self._currentType
	local typeName = typeof(goalValue)
	self._currentType = typeName

	local springGoals = unpackType(goalValue, typeName)
	local count = #springGoals
	self._springGoals = springGoals

	if typeName ~= currentType then
		self._currentValue = self._goalValue

		local springPositions = table.create(count, 0)
		local springVelocities = table.create(count, 0)
		for i, springGoal in ipairs(springGoals) do
			springPositions[i] = springGoal
		end
		self._springPositions = springPositions
		self._springVelocities = springVelocities

		SpringScheduler.remove(self)
		return true
	end

	if count == 0 then
		self._currentValue = self._goalValue
		return true
	end

	SpringScheduler.add(self)
	return false
end

local function Spring(goalState, speed, damping)
	if speed == nil then
		speed = 10
	end
	if damping == nil then
		damping = 1
	end

	local dependencySet = { [goalState] = true }
	if xtypeof(speed) == "State" then
		dependencySet[speed] = true
	end
	if xtypeof(damping) == "State" then
		dependencySet[damping] = true
	end

	local self = setmetatable({
		type = "State",
		kind = "Spring",
		dependencySet = dependencySet,
		dependentSet = setmetatable({}, v2),
		_speed = speed,
		_damping = damping,
		_goalState = goalState,
		_goalValue = nil,
		_currentType = nil,
		_currentValue = nil,

		_currentSpeed = unwrap(speed),
		_currentDamping = unwrap(damping),
		_springPositions = nil,
		_springGoals = nil,
		_springVelocities = nil,
	}, v)

	initDependency(self)

	goalState.dependentSet[self] = true
	self:update()

	return self
end

return Spring