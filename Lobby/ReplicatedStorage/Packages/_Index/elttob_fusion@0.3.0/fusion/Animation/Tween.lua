-- 4 of 4 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local checkLifetime = require(Package.Memory.checkLifetime)

local depend = require(Package.Graph.depend)
local evaluate = require(Package.Graph.evaluate)

local castToState = require(Package.State.castToState)
local peek = require(Package.State.peek)

local ExternalTime = require(Package.Animation.ExternalTime)
local Stopwatch = require(Package.Animation.Stopwatch)
local lerpType = require(Package.Animation.lerpType)
local getTweenRatio = require(Package.Animation.getTweenRatio)
local getTweenDuration = require(Package.Animation.getTweenDuration)

local nicknames = require(Package.Utility.nicknames)

local class = {}
class.type = "State"
class.kind = "Tween"
class.timeliness = "eager"

local METATABLE = table.freeze({ __index = class })

local function Tween(scope, goal, tweenInfo)
	local createdAt = os.clock()
	if castToState(scope) then
		External.logError("scopeMissing", nil, "Tweens", "myScope:Tween(goalState, tweenInfo)")
	end

	local goalState = castToState(goal)
	local stopwatch
	if goalState ~= nil then
		stopwatch = Stopwatch(scope, ExternalTime(scope))
	end

	local self = setmetatable({
		createdAt = createdAt,
		dependencySet = {},
		dependentSet = {},
		lastChange = nil,
		scope = scope,
		validity = "invalid",
		_activeDuration = nil,
		_activeElapsed = nil,
		_activeFrom = nil,
		_activeTo = nil,
		_activeTweenInfo = nil,
		_EXTREMELY_DANGEROUS_usedAsValue = peek(goal),
		_goal = goal,
		_stopwatch = stopwatch,
		_tweenInfo = tweenInfo or TweenInfo.new(),
	}, METATABLE)

	local function destroy()
		self.scope = nil
		for dependency in pairs(self.dependencySet) do
			dependency.dependentSet[self] = nil
		end
	end
	self.oldestTask = destroy
	nicknames[self.oldestTask] = "Tween"
	table.insert(scope, destroy)

	if goalState ~= nil then
		checkLifetime.bOutlivesA(
			scope,
			self.oldestTask,
			goalState.scope,
			goalState.oldestTask,
			checkLifetime.formatters.animationGoal
		)
	end

	local tweenInfoState = castToState(tweenInfo)
	if tweenInfoState ~= nil then
		checkLifetime.bOutlivesA(
			scope,
			self.oldestTask,
			tweenInfoState.scope,
			tweenInfoState.oldestTask,
			checkLifetime.formatters.parameter,
			"tween info"
		)
	end

	evaluate(self, true)

	return self
end

function class:get()
	return External.logError("stateGetWasRemoved")
end

function class:_evaluate(): boolean
	local goal = castToState(self._goal)

	if goal == nil then
		self._EXTREMELY_DANGEROUS_usedAsValue = self._goal
		return false
	end
	depend(self, goal)
	local newTweenTo = peek(goal)

	if newTweenTo ~= newTweenTo then
		External.logWarn("tweenNanGoal")
		return false
	end
	local stopwatch = self._stopwatch
	local tweenInfo = peek(self._tweenInfo)

	if
		self._activeTo ~= newTweenTo
		or self._activeElapsed < self._activeDuration and self._activeTweenInfo ~= tweenInfo
	then
		self._activeDuration = getTweenDuration(tweenInfo)
		self._activeFrom = self._EXTREMELY_DANGEROUS_usedAsValue
		self._activeTo = newTweenTo
		self._activeTweenInfo = tweenInfo
		stopwatch:zero()
		stopwatch:unpause()
	end
	depend(self, stopwatch)
	self._activeElapsed = peek(stopwatch)

	if
		self._activeFrom == self._activeTo
		or self._activeElapsed >= self._activeDuration
		or typeof(self._activeTo) ~= typeof(self._activeFrom)
	then
		self._activeFrom = self._activeTo
		self._activeElapsed = self._activeDuration
		stopwatch:pause()
	end

	local ratio = getTweenRatio(tweenInfo, self._activeElapsed)
	local oldValue = self._EXTREMELY_DANGEROUS_usedAsValue
	local newValue = lerpType(self._activeFrom, self._activeTo, ratio)

	if newValue ~= newValue then
		External.logWarn("tweenNanMotion")
		newValue = self._activeTo
	end

	self._EXTREMELY_DANGEROUS_usedAsValue = newValue
	return oldValue ~= newValue
end

table.freeze(class)
return Tween