local RunService = game:GetService("RunService")

local promise
local promise2

local Promise = {}
Promise.ClassName = "Promise"
Promise.__index = Promise

function Promise.isPromise(instance): boolean
	return type(instance) == "table" and instance.ClassName == "Promise"
end

function Promise.new(callback)
	local self = setmetatable({
		_pendingExecuteList = {},
		_unconsumedException = true,
		_source = "",
	}, Promise)

	if type(callback) == "function" then
		callback(self:_getResolveReject())
	end

	return self
end

function Promise.spawn(callback)
	local promise = Promise.new()

	task.spawn(callback, promise:_getResolveReject())

	return promise
end

function Promise.defer(callback)
	local promise = Promise.new()

	task.defer(callback, promise:_getResolveReject())

	return promise
end

function Promise.resolved(...)
	local count = select("#", ...)
	if count == 0 then
		return promise2
	elseif count == 1 and Promise.isPromise(...) then
		local v = ...

		if not v._pendingExecuteList then
			return v
		end
	end

	local promise = Promise.new()
	promise:Resolve(...)
	return promise
end

function Promise.rejected(...)
	local count = select("#", ...)
	local promise3

	if count == 0 then
		promise3 = promise
	else
		promise3 = Promise.new()
		promise3:_reject({ ... }, count)
	end
	return promise3
end

function Promise:IsPending(): boolean
	return self._pendingExecuteList ~= nil
end

function Promise:IsFulfilled(): boolean
	return self._fulfilled ~= nil
end

function Promise:IsRejected(): boolean
	return self._rejected ~= nil
end

function Promise:Wait()
	if self._fulfilled then
		return unpack(self._fulfilled, 1, self._valuesLength)
	elseif self._rejected then
		return error(tostring(self._rejected[1]), 2)
	end
	local bindableEvent = Instance.new("BindableEvent")

	self:Then(function()
		bindableEvent:Fire()
	end, function()
		bindableEvent:Fire()
	end)

	bindableEvent.Event:Wait()
	bindableEvent:Destroy()

	if self._rejected then
		return error(tostring(self._rejected[1]), 2)
	end
	return unpack(self._fulfilled, 1, self._valuesLength)
end

function Promise:Yield()
	if self._fulfilled then
		return true, unpack(self._fulfilled, 1, self._valuesLength)
	elseif self._rejected then
		return false, unpack(self._rejected, 1, self._valuesLength)
	end
	local bindableEvent = Instance.new("BindableEvent")

	self:Then(function()
		bindableEvent:Fire()
	end, function()
		bindableEvent:Fire()
	end)

	bindableEvent.Event:Wait()
	bindableEvent:Destroy()

	if self._fulfilled then
		return true, unpack(self._fulfilled, 1, self._valuesLength)
	elseif self._rejected then
		return false, unpack(self._rejected, 1, self._valuesLength)
	end
end

function Promise:Resolve(...)
	if not self._pendingExecuteList then
		return
	end

	local count = select("#", ...)
	if count == 0 then
		self:_fulfill({}, 0)
	elseif self == ... then
		self:Reject("TypeError: Resolved to self")
	elseif Promise.isPromise(...) then
		if count > 1 then
			local message = ("When resolving a promise, extra arguments are discarded! See:\n\n%s"):format(self._source)
			warn(message)
		end

		local v = ...
		if v._pendingExecuteList then
			v._unconsumedException = false
			v._pendingExecuteList[#v._pendingExecuteList + 1] = {
				function(...)
					self:Resolve(...)
				end,
				function(...)
					if self._pendingExecuteList then
						self:_reject({ ... }, select("#", ...))
					end
				end,
				nil,
			}
		elseif v._rejected then
			v._unconsumedException = false
			self:_reject(v._rejected, v._valuesLength)
		elseif v._fulfilled then
			self:_fulfill(v._fulfilled, v._valuesLength)
		else
			error("[Promise.Resolve] - Bad promise2 state")
		end
	elseif type(...) == "function" then
		if count > 1 then
			local message = ("When resolving a function, extra arguments are discarded! See:\n\n%s"):format(self._source)
			warn(message)
		end

		local args = { ... }
		args(self:_getResolveReject())
	else
		self:_fulfill({ ... }, count)
	end
end

function Promise:_fulfill(fulfilled, valuesLength)
	if not self._pendingExecuteList then
		return
	end

	self._fulfilled = fulfilled
	self._valuesLength = valuesLength

	local pendingExecuteList = self._pendingExecuteList
	self._pendingExecuteList = nil
	for _, list in pairs(pendingExecuteList) do
		self:_executeThen(unpack(list))
	end
end

function Promise:Reject(...)
	self:_reject({ ... }, select("#", ...))
end

function Promise:_reject(rejected, valuesLength)
	if not self._pendingExecuteList then
		return
	end

	self._rejected = rejected
	self._valuesLength = valuesLength

	local pendingExecuteList = self._pendingExecuteList
	self._pendingExecuteList = nil
	for _, list in pairs(pendingExecuteList) do
		self:_executeThen(unpack(list))
	end

	if self._unconsumedException and self._valuesLength > 0 then
		coroutine.resume(coroutine.create(function()
			RunService.Heartbeat:Wait()

			if self._unconsumedException then
				warn(("[Promise] - Uncaught exception in promise: %q"):format(tostring(self._rejected[1])))
			end
		end))
	end
end

function Promise:Then(callback, callback2)
	if type(callback2) == "function" then
		self._unconsumedException = false
	end

	if self._pendingExecuteList then
		local promise = Promise.new()
		self._pendingExecuteList[#self._pendingExecuteList + 1] = { callback, callback2, promise }
		return promise
	end
	return self:_executeThen(callback, callback2, nil)
end

function Promise:Tap(callback, callback2)
	local result = self:Then(callback, callback2)
	if result == self then
		return result
	end

	if result._fulfilled then
		return self
	elseif result._rejected then
		return self
	elseif result._pendingExecuteList then
		local function returnSelf()
			return self
		end

		return result:Then(returnSelf, returnSelf)
	end
	error("Bad result state")
end

function Promise:Finally(callback)
	return self:Then(callback, callback)
end

function Promise:Catch(callback)
	return self:Then(nil, callback)
end

function Promise:Destroy()
	self:_reject({}, 0)
end

function Promise:GetResults()
	if self._rejected then
		return false, unpack(self._rejected, 1, self._valuesLength)
	elseif self._fulfilled then
		return true, unpack(self._fulfilled, 1, self._valuesLength)
	end
	error("Still pending")
end

function Promise:_getResolveReject()
	return function(...)
		self:Resolve(...)
	end, function(...)
		self:_reject({ ... }, select("#", ...))
	end
end

function Promise:_executeThen(callback, callback2, object)
	if self._fulfilled then
		if type(callback) == "function" then
			if object then
				object:Resolve(callback(unpack(self._fulfilled, 1, self._valuesLength)))
				return object
			end
			local list = table.pack(callback(unpack(self._fulfilled, 1, self._valuesLength)))
			if list.n == 0 then
				return promise2
			elseif list.n == 1 and Promise.isPromise(list[1]) then
				return list[1]
			end
			local promise = Promise.new()

			promise:Resolve(table.unpack(list, 1, list.n))
			return promise
		end

		if object then
			object:_fulfill(self._fulfilled, self._valuesLength)
			return object
		end
		return self
	end

	if self._rejected then
		if type(callback2) == "function" then
			if object then
				object:Resolve(callback2(unpack(self._rejected, 1, self._valuesLength)))
				return object
			end
			local list = table.pack(callback2(unpack(self._rejected, 1, self._valuesLength)))
			if list.n == 0 then
				return promise2
			elseif list.n == 1 and Promise.isPromise(list[1]) then
				return list[1]
			end
			local promise = Promise.new()

			promise:Resolve(table.unpack(list, 1, list.n))
			return promise
		end

		if object then
			object:_reject(self._rejected, self._valuesLength)

			return object
		end
		return self
	end

	error("Internal error: still pending")
end

promise2 = Promise.new()
promise2:_fulfill({}, 0)

promise = Promise.new()
promise:_reject({}, 0)

return Promise