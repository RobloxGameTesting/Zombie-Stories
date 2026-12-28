local loaded = require(script.Parent.loader).load(script)

local MaidTaskUtils = loaded("MaidTaskUtils")

local Subscription = {}
Subscription.ClassName = "Subscription"
Subscription.__index = Subscription

local _ = {
	PENDING = "pending",
	FAILED = "failed",
	COMPLETE = "complete",
	CANCELLED = "cancelled",
}

function Subscription.new(fireCallback, failCallback, completeCallback, onSubscribe)
	assert(type(fireCallback) == "function" or fireCallback == nil, "Bad fireCallback")
	assert(type(failCallback) == "function" or failCallback == nil, "Bad failCallback")
	assert(type(completeCallback) == "function" or completeCallback == nil, "Bad completeCallback")

	return setmetatable({
		_state = "pending",
		_source = "",
		_fireCallback = fireCallback,
		_failCallback = failCallback,
		_completeCallback = completeCallback,
		_onSubscribe = onSubscribe,
	}, Subscription)
end

function Subscription:Fire(...)
	if self._state == "pending" then
		if self._fireCallback then
			self._fireCallback(...)
		end
	elseif self._state == "cancelled" then
		warn("[Subscription.Fire] - We are cancelled, but events are still being pushed")
	end
end

function Subscription:Fail()
	if self._state ~= "pending" then
		return
	end

	self._state = "failed"

	if self._failCallback then
		self._failCallback()
	end

	self:_doCleanup()
end

function Subscription:GetFireFailComplete()
	return function(...)
		self:Fire(...)
	end, function(...)
		self:Fail(...)
	end, function(...)
		self:Complete(...)
	end
end

function Subscription:GetFailComplete()
	return function(...)
		self:Fail(...)
	end, function(...)
		self:Complete(...)
	end
end

function Subscription:Complete()
	if self._state ~= "pending" then
		return
	end

	self._state = "complete"
	if self._completeCallback then
		self._completeCallback()
	end

	self:_doCleanup()
end

function Subscription:IsPending(): boolean
	return self._state == "pending"
end

function Subscription:_giveCleanup(task)
	assert(task, "Bad task")
	assert(not self._cleanupTask, "Already have _cleanupTask")

	if self._state ~= "pending" then
		MaidTaskUtils.doTask(task)
		return
	end

	self._cleanupTask = task
end

function Subscription:_doCleanup()
	if self._cleanupTask then
		local cleanupTask = self._cleanupTask
		self._cleanupTask = nil
		MaidTaskUtils.doTask(cleanupTask)
	end
end

function Subscription:Destroy()
	if self._state == "pending" then
		self._state = "cancelled"
	end

	self:_doCleanup()
end

function Subscription:Disconnect()
	self:Destroy()
end

return Subscription