local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local Types = require(Package.Types)
local TweenScheduler = require(Package.Animation.TweenScheduler)
local useDependency = require(Package.Dependencies.useDependency)
local initDependency = require(Package.Dependencies.initDependency)
local logError = require(Package.Logging.logError)
local logErrorNonFatal = require(Package.Logging.logErrorNonFatal)
local xtypeof = require(Package.Utility.xtypeof)

local class = {}

local v = { __index = class }
local v2 = { __mode = "k" }

function class:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end
	return self._currentValue
end

function class:update(): boolean
	local nextValue = self._goalState:get(false)

	if nextValue == self._nextValue and not self._currentlyAnimating then
		return false
	end

	local tweenInfo = self._tweenInfo
	if self._tweenInfoIsState then
		tweenInfo = tweenInfo:get()
	end

	if typeof(tweenInfo) ~= "TweenInfo" then
		logErrorNonFatal("mistypedTweenInfo", nil, typeof(tweenInfo))
		return false
	end

	self._prevValue = self._currentValue
	self._nextValue = nextValue

	self._currentTweenStartTime = os.clock()
	self._currentTweenInfo = tweenInfo

	local currentTweenDuration = tweenInfo.DelayTime + tweenInfo.Time
	if tweenInfo.Reverses then
		currentTweenDuration += tweenInfo.Time
	end
	currentTweenDuration *= tweenInfo.RepeatCount + 1
	self._currentTweenDuration = currentTweenDuration

	TweenScheduler.add(self)

	return false
end

local function Tween(goalState, key)
	local result = goalState:get(false)

	if key == nil then
		key = TweenInfo.new()
	end

	local dependencySet = { [goalState] = true }
	local isState = xtypeof(key) == "State"

	if isState then
		dependencySet[key] = true
	end

	local v3 = key
	if isState then
		v3 = v3:get()
	end

	if typeof(v3) ~= "TweenInfo" then
		logError("mistypedTweenInfo", nil, typeof(v3))
	end

	local self = setmetatable({
		type = "State",
		kind = "Tween",
		dependencySet = dependencySet,
		dependentSet = setmetatable({}, v2),
		_goalState = goalState,
		_tweenInfo = key,
		_tweenInfoIsState = isState,
		_prevValue = result,
		_nextValue = result,
		_currentValue = result,
		_currentTweenInfo = key,
		_currentTweenDuration = 0,
		_currentTweenStartTime = 0,
		_currentlyAnimating = false,
	}, v)

	initDependency(self)

	goalState.dependentSet[self] = true

	return self
end

return Tween