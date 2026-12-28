local loaded = require(script.Parent.loader).load(script)

local RunService = game:GetService("RunService")

local Spring = loaded("Spring")
local Maid = loaded("Maid")
local Signal = loaded("Signal")
local StepUtils = loaded("StepUtils")
local Observable = loaded("Observable")
local SpringUtils = loaded("SpringUtils")
local Blend = loaded("Blend")
local Rx = loaded("Rx")

local SpringObject = {}
SpringObject.ClassName = "SpringObject"
SpringObject.__index = SpringObject

function SpringObject.new(target, speed, damper)
	local self = setmetatable({
		_maid = Maid.new(),
		Changed = Signal.new(),
	}, SpringObject)

	self._maid:GiveTask(self.Changed)

	if target then
		self.Target = target
	else
		self:_getSpringForType(0)
	end

	if speed then
		self.Speed = speed
	end

	if damper then
		self.Damper = damper
	end

	return self
end

function SpringObject.isSpringObject(value): boolean
	return type(value) == "table" and getmetatable(value) == SpringObject
end

function SpringObject:ObserveRenderStepped()
	return self:ObserveOnSignal(RunService.RenderStepped)
end

function SpringObject:ObserveVelocityOnRenderStepped()
	return self:ObserveVelocityOnSignal(RunService.RenderStepped)
end

function SpringObject:ObserveVelocityOnSignal(renderStepped)
	return Observable.new(function(resolve)
		local maid = Maid.new()

		local fn, v = StepUtils.bindToSignal(renderStepped, function()
			local animating = SpringUtils.animating(self._currentSpring)
			if animating then
				resolve:Fire(SpringUtils.fromLinearIfNeeded(self._currentSpring.Velocity))
			else
				resolve:Fire(SpringUtils.fromLinearIfNeeded(0 * self._currentSpring.Velocity))
			end
			return animating
		end)

		maid:GiveTask(v)
		maid:GiveTask(self.Changed:Connect(fn))
		fn()

		return maid
	end)
end

function SpringObject:ObserveOnSignal(renderStepped)
	return Observable.new(function(resolve)
		local maid = Maid.new()

		local fn, v = StepUtils.bindToSignal(renderStepped, function()
			local animating, v = SpringUtils.animating(self._currentSpring)
			resolve:Fire(SpringUtils.fromLinearIfNeeded(v))
			return animating
		end)

		maid:GiveTask(v)
		maid:GiveTask(self.Changed:Connect(fn))
		fn()

		return maid
	end)
end

function SpringObject:IsAnimating()
	return (SpringUtils.animating(self._currentSpring))
end

function SpringObject:Impulse(linearIfNeeded)
	self._currentSpring:Impulse(SpringUtils.toLinearIfNeeded(linearIfNeeded))
	self.Changed:Fire()
end

function SpringObject:TimeSkip(delta)
	assert(type(delta) == "number", "Bad delta")

	self._currentSpring:TimeSkip(delta)
	self.Changed:Fire()
end

function SpringObject:__index(key)
	if key == "Value" or key == "Position" or key == "p" then
		return SpringUtils.fromLinearIfNeeded(self._currentSpring.Value)
	elseif key == "Velocity" or key == "v" then
		return SpringUtils.fromLinearIfNeeded(self._currentSpring.Velocity)
	elseif key == "Target" or key == "t" then
		return SpringUtils.fromLinearIfNeeded(self._currentSpring.Target)
	elseif key == "Damper" or key == "d" then
		return self._currentSpring.Damper
	elseif key == "Speed" or key == "s" then
		return self._currentSpring.Speed
	elseif key == "Clock" then
		return self._currentSpring.Clock
	elseif SpringObject[key] then
		return SpringObject[key]
	end
	error(("%q is not a member of SpringObject"):format(tostring(key)))
end

function SpringObject:__newindex(key, value)
	if key == "Value" or key == "Position" or key == "p" then
		local propertyObservable = Blend.toPropertyObservable(value) or Rx.of(value)

		self._maid._valueSub = propertyObservable:Subscribe(function(p)
			local linearIfNeeded = SpringUtils.toLinearIfNeeded(p)
			self:_getSpringForType(linearIfNeeded).Value = linearIfNeeded
			self.Changed:Fire()
		end)
	elseif key == "Velocity" or key == "v" then
		local propertyObservable = Blend.toPropertyObservable(value) or Rx.of(value)

		self._maid._velocitySub = propertyObservable:Subscribe(function(p)
			local velocity = SpringUtils.toLinearIfNeeded(p)

			self:_getSpringForType(0 * velocity).Velocity = velocity
			self.Changed:Fire()
		end)
	elseif key == "Target" or key == "t" then
		local propertyObservable = Blend.toPropertyObservable(value) or Rx.of(value)

		self._maid._targetSub = propertyObservable:Subscribe(function(p)
			local target = SpringUtils.toLinearIfNeeded(p)
			self:_getSpringForType(target).Target = target

			self.Changed:Fire()
		end)
	elseif key == "Damper" or key == "d" then
		local numberObservable = assert(Blend.toNumberObservable(value), "Invalid damper")

		self._maid._damperSub = numberObservable:Subscribe(function(damper)
			assert(type(damper) == "number", "Bad damper")

			self._currentSpring.Damper = damper
			self.Changed:Fire()
		end)
	elseif key == "Speed" or key == "s" then
		local numberObservable = assert(Blend.toNumberObservable(value), "Invalid speed")

		self._maid._speedSub = numberObservable:Subscribe(function(damper)
			assert(type(damper) == "number", "Bad damper")

			self._currentSpring.Speed = damper
			self.Changed:Fire()
		end)
	elseif key == "Clock" then
		assert(type(value) == "function", "Bad clock value")
		self._currentSpring.Clock = value
		self.Changed:Fire()
	else
		error(("%q is not a member of SpringObject"):format(tostring(key)))
	end
end

function SpringObject:_getSpringForType(value)
	if rawget(self, "_currentSpring") == nil then
		rawset(self, "_currentSpring", Spring.new(value))
		return self._currentSpring
	end
	local typeName = typeof(SpringUtils.fromLinearIfNeeded(self._currentSpring.Value))
	if typeName == typeof(value) then
		return self._currentSpring
	end
	local d = self._currentSpring.d
	local s = self._currentSpring.s

	self._currentSpring = Spring.new(value)
	self._currentSpring.Speed = s
	self._currentSpring.Damper = d
	return self._currentSpring
end

function SpringObject:Destroy()
	self._maid:DoCleaning()
	setmetatable(self, nil)
end

return SpringObject