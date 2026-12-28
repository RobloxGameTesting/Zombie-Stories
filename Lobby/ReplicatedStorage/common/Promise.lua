-- 93 of 93 functions are the same as in promise 4.0.0 (evaera/roblox-lua-promise, MIT) and take their names from there

local MODE_KEY_METATABLE = { __mode = "k" }

local function isCallable(value): boolean -- 13 equivalent calls inferred from this helper
	if type(value) == "function" then
		return true
	end

	if type(value) == "table" then
		local metatable = getmetatable(value)
		if metatable and type(rawget(metatable, "__call")) == "function" then
			return true
		end
	end

	return false
end

local function makeEnum(enumName, members)
	local enum = {}

	for _, memberName in ipairs(members) do
		enum[memberName] = memberName
	end

	return setmetatable(enum, {
		__index = function(_, key)
			error(string.format("%s is not in %s!", key, enumName), 2)
		end,
		__newindex = function()
			error(string.format("Creating new members in %s is not allowed!", enumName), 2)
		end,
	})
end

local Error = {
	Kind = makeEnum("Promise.Error.Kind", {
		"ExecutionError",
		"AlreadyCancelled",
		"NotResolvedInTime",
		"TimedOut",
	}),
}
Error.__index = Error

function Error.new(options, parent)
	options = options or {}
	return setmetatable({
		error = tostring(options.error) or "[This error has no error text.]",
		trace = options.trace,
		context = options.context,
		kind = options.kind,
		parent = parent,
		createdTick = os.clock(),
		createdTrace = debug.traceback(),
	}, Error)
end

function Error.is(anything): boolean
	if type(anything) == "table" then
		local metatable = getmetatable(anything)

		if type(metatable) == "table" then
			return rawget(anything, "error") ~= nil and type(rawget(metatable, "extend")) == "function"
		end
	end

	return false
end

function Error.isKind(anything, kind)
	assert(kind ~= nil, "Argument #2 to Promise.Error.isKind must not be nil")

	return Error.is(anything) and anything.kind == kind
end

function Error:extend(options)
	options = options or {}

	options.kind = options.kind or self.kind

	return Error.new(options, self)
end

function Error:getErrorChain()
	local runtimeErrors = { self }

	while runtimeErrors[#runtimeErrors].parent do
		table.insert(runtimeErrors, runtimeErrors[#runtimeErrors].parent)
	end

	return runtimeErrors
end

function Error:__tostring(): string
	local errorStrings = {
		string.format("-- Promise.Error(%s) --", self.kind or "?"),
	}

	for _, runtimeError in ipairs(self:getErrorChain()) do
		table.insert(
			errorStrings,
			table.concat({
				runtimeError.trace or runtimeError.error,
				runtimeError.context,
			}, "\n")
		)
	end

	return table.concat(errorStrings, "\n")
end

local function pack(...)
	return select("#", ...), { ... }
end

local function packResult(success, ...)
	return success, select("#", ...), { ... }
end

local function makeErrorHandler(traceback) -- 1 equivalent call inferred from this helper
	assert(traceback ~= nil, "traceback is nil")

	return function(err)
		if type(err) == "table" then
			return err
		end

		return Error.new({
			error = err,
			kind = Error.Kind.ExecutionError,
			trace = debug.traceback(tostring(err), 2),
			context = "Promise created at:\n\n" .. traceback,
		})
	end
end

local function runExecutor(traceback, callback, ...)
	return packResult(xpcall(callback, makeErrorHandler(traceback), ...)) -- inferred equivalent call
end

local function createAdvancer(traceback, callback, resolve, reject) -- 2 equivalent calls inferred from this helper
	return function(...)
		local ok, resultLength, result = runExecutor(traceback, callback, ...)

		if ok then
			resolve(unpack(result, 1, resultLength))
		else
			reject(result[1])
		end
	end
end

local function isEmpty(queuedReject): boolean -- 1 equivalent call inferred from this helper
	return next(queuedReject) == nil
end

local Promise = {
	Error = Error,
	Status = makeEnum("Promise.Status", { "Started", "Resolved", "Rejected", "Cancelled" }),
	_getTime = os.clock,
	_timeEvent = game:GetService("RunService").Heartbeat,
	_unhandledRejectionCallbacks = {},
}
Promise.prototype = {}
Promise.__index = Promise.prototype

function Promise._new(traceback, callback, parent)
	if parent ~= nil and not Promise.is(parent) then
		error("Argument #2 to Promise.new must be a promise or nil", 2)
	end

	local self = {
		_thread = nil,

		_source = traceback,
		_status = Promise.Status.Started,
		_values = nil,
		_valuesLength = -1,
		_unhandledRejection = true,

		_queuedResolve = {},
		_queuedReject = {},
		_queuedFinally = {},
		_cancellationHook = nil,

		_parent = parent,
		_consumers = setmetatable({}, MODE_KEY_METATABLE),
	}

	if parent and parent._status == Promise.Status.Started then
		parent._consumers[self] = true
	end

	setmetatable(self, Promise)

	local function resolve(...)
		self:_resolve(...)
	end

	local function reject(...)
		self:_reject(...)
	end

	local function onCancel(cancellationHook): boolean
		if cancellationHook then
			if self._status == Promise.Status.Cancelled then
				cancellationHook()
			else
				self._cancellationHook = cancellationHook
			end
		end

		return self._status == Promise.Status.Cancelled
	end

	self._thread = coroutine.create(function()
		local ok, _, result = runExecutor(self._source, callback, resolve, reject, onCancel)

		if not ok then
			reject(result[1])
		end
	end)

	task.spawn(self._thread)

	return self
end

function Promise.new(executor)
	return Promise._new(debug.traceback(nil, 2), executor)
end

function Promise:__tostring(): string
	return string.format("Promise(%s)", self._status)
end

function Promise.defer(executor)
	local traceback = debug.traceback(nil, 2)

	local promise = Promise._new(traceback, function(resolve, reject, onCancel)
		local connection
		connection = Promise._timeEvent:Connect(function()
			connection:Disconnect()
			local ok, _, result = runExecutor(traceback, executor, resolve, reject, onCancel)

			if not ok then
				reject(result[1])
			end
		end)
	end)

	return promise
end

Promise.async = Promise.defer

function Promise.resolve(...)
	local length, values = pack(...)
	return Promise._new(debug.traceback(nil, 2), function(callback)
		callback(unpack(values, 1, length))
	end)
end

function Promise.reject(...)
	local length, values = pack(...)
	return Promise._new(debug.traceback(nil, 2), function(_, reject)
		reject(unpack(values, 1, length))
	end)
end

function Promise._try(traceback, callback, ...)
	local valuesLength, values = pack(...)

	return Promise._new(traceback, function(resolve)
		resolve(callback(unpack(values, 1, valuesLength)))
	end)
end

function Promise.try(callback, ...)
	return Promise._try(debug.traceback(nil, 2), callback, ...)
end

function Promise._all(traceback, promises, amount)
	if type(promises) ~= "table" then
		error(string.format("Please pass a list of promises to %s", "Promise.all"), 3)
	end

	for i, promise in pairs(promises) do
		if not Promise.is(promise) then
			error(string.format("Non-promise value passed into %s at index %s", "Promise.all", tostring(i)), 3)
		end
	end

	if #promises == 0 or amount == 0 then
		return Promise.resolve({})
	end

	return Promise._new(traceback, function(resolve, reject, onCancel)
		local resolvedValues = {}
		local newPromises = {}

		local resolvedCount = 0
		local rejectedCount = 0
		local done = false

		local function cancel() -- 3 equivalent calls inferred from this helper
			for _, newPromise in ipairs(newPromises) do
				newPromise:cancel()
			end
		end

		local function resolveOne(key, ...)
			if done then
				return
			end

			resolvedCount += 1

			if amount == nil then
				resolvedValues[key] = ...
			else
				resolvedValues[resolvedCount] = ...
			end

			if resolvedCount >= (amount or #promises) then
				done = true
				resolve(resolvedValues)
				cancel() -- inferred equivalent call
			end
		end

		onCancel(cancel)

		for i, promise in ipairs(promises) do
			newPromises[i] = promise:andThen(function(...)
				resolveOne(i, ...)
			end, function(...)
				rejectedCount += 1

				if amount == nil or #promises - rejectedCount < amount then
					cancel() -- inferred equivalent call
					done = true

					reject(...)
				end
			end)
		end

		if done then
			cancel() -- inferred equivalent call
		end
	end)
end

function Promise.all(promises)
	return Promise._all(debug.traceback(nil, 2), promises)
end

function Promise.fold(list, reducer, initialValue)
	assert(type(list) == "table", "Bad argument #1 to Promise.fold: must be a table")
	assert(isCallable(reducer), "Bad argument #2 to Promise.fold: must be a function") -- inferred equivalent call

	local accumulator = Promise.resolve(initialValue)
	return Promise.each(list, function(a, b)
		accumulator = accumulator:andThen(function(p)
			return reducer(p, a, b)
		end)
	end):andThen(function()
		return accumulator
	end)
end

function Promise.some(promises, count)
	assert(type(count) == "number", "Bad argument #2 to Promise.some: must be a number")

	return Promise._all(debug.traceback(nil, 2), promises, count)
end

function Promise.any(promises)
	return Promise._all(debug.traceback(nil, 2), promises, 1):andThen(function(list)
		return list[1]
	end)
end

function Promise.allSettled(promises)
	if type(promises) ~= "table" then
		error(string.format("Please pass a list of promises to %s", "Promise.allSettled"), 2)
	end

	for i, promise in pairs(promises) do
		if not Promise.is(promise) then
			error(string.format("Non-promise value passed into %s at index %s", "Promise.allSettled", tostring(i)), 2)
		end
	end

	if #promises == 0 then
		return Promise.resolve({})
	end

	return Promise._new(debug.traceback(nil, 2), function(resolve, _, onCancel)
		local fates = {}
		local newPromises = {}

		local finishedCount = 0

		local function resolveOne(key, ...)
			finishedCount += 1

			fates[key] = ...

			if finishedCount >= #promises then
				resolve(fates)
			end
		end

		onCancel(function()
			for _, promise in ipairs(newPromises) do
				promise:cancel()
			end
		end)

		for i, promise in ipairs(promises) do
			newPromises[i] = promise:finally(function(...)
				resolveOne(i, ...)
			end)
		end
	end)
end

function Promise.race(promises)
	assert(type(promises) == "table", string.format("Please pass a list of promises to %s", "Promise.race"))

	for i, promise in pairs(promises) do
		assert(
			Promise.is(promise),
			string.format("Non-promise value passed into %s at index %s", "Promise.race", tostring(i))
		)
	end

	return Promise._new(debug.traceback(nil, 2), function(resolve, reject, onCancel)
		local newPromises = {}
		local finished = false

		local function cancel() -- 2 equivalent calls inferred from this helper
			for _, newPromise in ipairs(newPromises) do
				newPromise:cancel()
			end
		end

		local function finalize(callback) -- 3 equivalent calls inferred from this helper
			return function(...)
				cancel() -- inferred equivalent call
				finished = true
				return callback(...)
			end
		end

		if onCancel(finalize(reject)) then -- inferred equivalent call
			return
		end

		for i, promise in ipairs(promises) do
			newPromises[i] = promise:andThen(finalize(resolve), finalize(reject)) -- inferred equivalent call
		end

		if finished then
			cancel() -- inferred equivalent call
		end
	end)
end

function Promise.each(list, predicate)
	assert(type(list) == "table", string.format("Please pass a list of promises to %s", "Promise.each"))
	assert(isCallable(predicate), string.format("Please pass a handler function to %s!", "Promise.each")) -- inferred equivalent call

	return Promise._new(debug.traceback(nil, 2), function(resolve, reject, onCancel)
		local results = {}
		local promisesToCancel = {}

		local cancelled = false

		local function cancel() -- 5 equivalent calls inferred from this helper
			for _, v in ipairs(promisesToCancel) do
				v:cancel()
			end
		end

		onCancel(function()
			cancelled = true
			cancel() -- inferred equivalent call
		end)

		local preprocessedList = {}

		for index, value in ipairs(list) do
			if Promise.is(value) then
				if value:getStatus() == Promise.Status.Cancelled then
					cancel() -- inferred equivalent call
					return reject(Error.new({
						error = "Promise is cancelled",
						kind = Error.Kind.AlreadyCancelled,
						context = string.format(
							"The Promise that was part of the array at index %d passed into Promise.each was already cancelled when Promise.each began.\n\nThat Promise was created at:\n\n%s",
							index,
							value._source
						),
					}))
				elseif value:getStatus() == Promise.Status.Rejected then
					cancel() -- inferred equivalent call
					return reject(select(2, value:await()))
				end

				local ourPromise = value:andThen(function(...)
					return ...
				end)

				table.insert(promisesToCancel, ourPromise)
				preprocessedList[index] = ourPromise
			else
				preprocessedList[index] = value
			end
		end

		for index, value in ipairs(preprocessedList) do
			if Promise.is(value) then
				local success
				success, value = value:await()

				if not success then
					cancel() -- inferred equivalent call
					return reject(value)
				end
			end

			if cancelled then
				return
			end

			local predicatePromise = Promise.resolve(predicate(value, index))

			table.insert(promisesToCancel, predicatePromise)

			local success, result = predicatePromise:await()

			if not success then
				cancel() -- inferred equivalent call
				return reject(result)
			end

			results[index] = result
		end

		resolve(results)
	end)
end

function Promise.is(object)
	if type(object) ~= "table" then
		return false
	end

	local objectMetatable = getmetatable(object)

	if objectMetatable == Promise then
		return true
	elseif objectMetatable == nil then
		return isCallable(object.andThen) -- inferred equivalent call
	elseif
		type(objectMetatable) == "table"
		and type(rawget(objectMetatable, "__index")) == "table"
		and isCallable(rawget(rawget(objectMetatable, "__index"), "andThen")) -- inferred equivalent call
	then
		return true
	end

	return false
end

function Promise.promisify(callback)
	return function(...)
		return Promise._try(debug.traceback(nil, 2), callback, ...)
	end
end

local first
local connection

function Promise.delay(seconds)
	assert(type(seconds) == "number", "Bad argument #1 to Promise.delay, must be a number.")

	if not (seconds >= 1 / 60) or seconds == math.huge then
		seconds = 1 / 60
	end

	return Promise._new(debug.traceback(nil, 2), function(resolve, _, onCancel)
		local startTime = Promise._getTime()
		local endTime = startTime + seconds

		local node = {
			resolve = resolve,
			startTime = startTime,
			endTime = endTime,
		}

		if connection == nil then
			first = node
			connection = Promise._timeEvent:Connect(function()
				local threadStart = Promise._getTime()

				while first ~= nil and threadStart > first.endTime do
					local current = first
					first = current.next

					if first == nil then
						connection:Disconnect()
						connection = nil
					else
						first.previous = nil
					end

					current.resolve(Promise._getTime() - current.startTime)
				end
			end)
		elseif endTime > first.endTime then
			local current = first
			local next = current.next

			while next ~= nil and endTime > next.endTime do
				current = next
				next = current.next
			end

			current.next = node
			node.previous = current

			if next ~= nil then
				node.next = next
				next.previous = node
			end
		else
			node.next = first
			first.previous = node
			first = node
		end

		onCancel(function()
			local next = node.next

			if first == node then
				if next == nil then
					connection:Disconnect()
					connection = nil
				else
					next.previous = nil
				end
				first = next
			else
				local previous = node.previous

				previous.next = next

				if next ~= nil then
					next.previous = previous
				end
			end
		end)
	end)
end

function Promise.prototype.timeout(self, seconds, rejectionValue)
	local traceback = debug.traceback(nil, 2)

	return Promise.race({
		Promise.delay(seconds):andThen(function()
			return Promise.reject(rejectionValue == nil and Error.new({
				kind = Error.Kind.TimedOut,
				error = "Timed out",
				context = string.format(
					"Timeout of %d seconds exceeded.\n:timeout() called at:\n\n%s",
					seconds,
					traceback
				),
			}) or rejectionValue)
		end),
		self,
	})
end

function Promise.prototype:getStatus()
	return self._status
end

function Promise.prototype:_andThen(traceback, successHandler, failureHandler)
	self._unhandledRejection = false

	if self._status == Promise.Status.Cancelled then
		local promise = Promise.new(function() end)
		promise:cancel()

		return promise
	end

	return Promise._new(traceback, function(resolve, reject, onCancel)
		local successCallback = resolve
		if successHandler then
			successCallback = createAdvancer(traceback, successHandler, resolve, reject) -- inferred equivalent call
		end

		local failureCallback = reject
		if failureHandler then
			failureCallback = createAdvancer(traceback, failureHandler, resolve, reject) -- inferred equivalent call
		end

		if self._status == Promise.Status.Started then
			table.insert(self._queuedResolve, successCallback)
			table.insert(self._queuedReject, failureCallback)

			onCancel(function()
				if self._status == Promise.Status.Started then
					table.remove(self._queuedResolve, table.find(self._queuedResolve, successCallback))
					table.remove(self._queuedReject, table.find(self._queuedReject, failureCallback))
				end
			end)
		elseif self._status == Promise.Status.Resolved then
			successCallback(unpack(self._values, 1, self._valuesLength))
		elseif self._status == Promise.Status.Rejected then
			failureCallback(unpack(self._values, 1, self._valuesLength))
		end
	end, self)
end

function Promise.prototype:andThen(successHandler, failureHandler)
	assert(
		successHandler == nil or isCallable(successHandler), -- inferred equivalent call
		string.format("Please pass a handler function to %s!", "Promise:andThen")
	)
	assert(
		failureHandler == nil or isCallable(failureHandler), -- inferred equivalent call
		string.format("Please pass a handler function to %s!", "Promise:andThen")
	)

	return self:_andThen(debug.traceback(nil, 2), successHandler, failureHandler)
end

function Promise.prototype:catch(failureHandler)
	assert(
		failureHandler == nil or isCallable(failureHandler), -- inferred equivalent call
		string.format("Please pass a handler function to %s!", "Promise:catch")
	)
	return self:_andThen(debug.traceback(nil, 2), nil, failureHandler)
end

function Promise.prototype:tap(tapHandler)
	assert(isCallable(tapHandler), string.format("Please pass a handler function to %s!", "Promise:tap")) -- inferred equivalent call
	return self:_andThen(debug.traceback(nil, 2), function(...)
		local callbackReturn = tapHandler(...)

		if Promise.is(callbackReturn) then
			local length, values = pack(...)
			return callbackReturn:andThen(function()
				return unpack(values, 1, length)
			end)
		end

		return ...
	end)
end

function Promise.prototype:andThenCall(callback, ...)
	assert(isCallable(callback), string.format("Please pass a handler function to %s!", "Promise:andThenCall")) -- inferred equivalent call
	local length, values = pack(...)
	return self:_andThen(debug.traceback(nil, 2), function()
		return callback(unpack(values, 1, length))
	end)
end

function Promise.prototype:andThenReturn(...)
	local length, values = pack(...)
	return self:_andThen(debug.traceback(nil, 2), function()
		return unpack(values, 1, length)
	end)
end

function Promise.prototype:cancel()
	if self._status ~= Promise.Status.Started then
		return
	end

	self._status = Promise.Status.Cancelled

	if self._cancellationHook then
		self._cancellationHook()
	end

	coroutine.close(self._thread)

	if self._parent then
		self._parent:_consumerCancelled(self)
	end

	for child in pairs(self._consumers) do
		child:cancel()
	end

	self:_finalize()
end

function Promise.prototype:_consumerCancelled(consumer)
	if self._status ~= Promise.Status.Started then
		return
	end

	self._consumers[consumer] = nil

	if next(self._consumers) == nil then
		self:cancel()
	end
end

function Promise.prototype:_finally(traceback, finallyHandler)
	self._unhandledRejection = false

	local promise = Promise._new(traceback, function(resolve, reject, onCancel)
		local handlerPromise

		onCancel(function()
			self:_consumerCancelled(self)

			if handlerPromise then
				handlerPromise:cancel()
			end
		end)

		local finallyCallback = resolve
		if finallyHandler then
			finallyCallback = function(...)
				local callbackReturn = finallyHandler(...)

				if Promise.is(callbackReturn) then
					handlerPromise = callbackReturn

					callbackReturn:finally(function(status)
						if status ~= Promise.Status.Rejected then
							resolve(self)
						end
					end)
						:catch(function(...)
							reject(...)
						end)
				else
					resolve(self)
				end
			end
		end

		if self._status == Promise.Status.Started then
			table.insert(self._queuedFinally, finallyCallback)
		else
			finallyCallback(self._status)
		end
	end)

	return promise
end

function Promise.prototype:finally(finallyHandler)
	assert(
		finallyHandler == nil or isCallable(finallyHandler), -- inferred equivalent call
		string.format("Please pass a handler function to %s!", "Promise:finally")
	)
	return self:_finally(debug.traceback(nil, 2), finallyHandler)
end

function Promise.prototype:finallyCall(callback, ...)
	assert(isCallable(callback), string.format("Please pass a handler function to %s!", "Promise:finallyCall")) -- inferred equivalent call
	local length, values = pack(...)
	return self:_finally(debug.traceback(nil, 2), function()
		return callback(unpack(values, 1, length))
	end)
end

function Promise.prototype:finallyReturn(...)
	local length, values = pack(...)
	return self:_finally(debug.traceback(nil, 2), function()
		return unpack(values, 1, length)
	end)
end

function Promise.prototype:awaitStatus()
	self._unhandledRejection = false

	if self._status == Promise.Status.Started then
		local thread = coroutine.running()

		self:finally(function()
			task.spawn(thread)
		end)
			:catch(
				function() end
			)

		coroutine.yield()
	end

	if self._status == Promise.Status.Resolved then
		return self._status, unpack(self._values, 1, self._valuesLength)
	elseif self._status == Promise.Status.Rejected then
		return self._status, unpack(self._values, 1, self._valuesLength)
	end

	return self._status
end

local function awaitHelper(p, ...)
	return p == Promise.Status.Resolved, ...
end

function Promise.prototype:await()
	return awaitHelper(self:awaitStatus())
end

local function expectHelper(status, ...)
	if status ~= Promise.Status.Resolved then
		error(... == nil and "Expected Promise rejected with no value." or ..., 3)
	end

	return ...
end

function Promise.prototype:expect()
	return expectHelper(self:awaitStatus())
end

Promise.prototype.awaitValue = Promise.prototype.expect

function Promise.prototype:_unwrap()
	if self._status == Promise.Status.Started then
		error("Promise has not resolved or rejected.", 2)
	end

	local success = self._status == Promise.Status.Resolved

	return success, unpack(self._values, 1, self._valuesLength)
end

function Promise.prototype:_resolve(...)
	if self._status ~= Promise.Status.Started then
		if Promise.is((...)) then
			(...):_consumerCancelled(self)
		end
		return
	end

	if Promise.is((...)) then
		if select("#", ...) > 1 then
			local message = string.format(
				"When returning a Promise from andThen, extra arguments are discarded! See:\n\n%s",
				self._source
			)
			warn(message)
		end

		local chainedPromise = ...

		local promise = chainedPromise:andThen(function(...)
			self:_resolve(...)
		end, function(...)
			local maybeRuntimeError = chainedPromise._values[1]

			if chainedPromise._error then
				maybeRuntimeError = Error.new({
					error = chainedPromise._error,
					kind = Error.Kind.ExecutionError,
					context = "[No stack trace available as this Promise originated from an older version of the Promise library (< v2)]",
				})
			end

			if Error.isKind(maybeRuntimeError, Error.Kind.ExecutionError) then
				return self:_reject(maybeRuntimeError:extend({
					error = "This Promise was chained to a Promise that errored.",
					trace = "",
					context = string.format(
						"The Promise at:\n\n%s\n...Rejected because it was chained to the following Promise, which encountered an error:\n",
						self._source
					),
				}))
			end

			self:_reject(...)
		end)

		if promise._status == Promise.Status.Cancelled then
			self:cancel()
		elseif promise._status == Promise.Status.Started then
			self._parent = promise
			promise._consumers[self] = true
		end

		return
	end

	self._status = Promise.Status.Resolved
	self._valuesLength, self._values = pack(...)

	for _, callback in ipairs(self._queuedResolve) do
		coroutine.wrap(callback)(...)
	end

	self:_finalize()
end

function Promise.prototype:_reject(...)
	if self._status ~= Promise.Status.Started then
		return
	end

	self._status = Promise.Status.Rejected
	self._valuesLength, self._values = pack(...)

	if isEmpty(self._queuedReject) then -- inferred equivalent call
		local err = tostring((...))

		coroutine.wrap(function()
			Promise._timeEvent:Wait()

			if not self._unhandledRejection then
				return
			end

			local message = string.format("Unhandled Promise rejection:\n\n%s\n\n%s", err, self._source)

			for _, callback in ipairs(Promise._unhandledRejectionCallbacks) do
				task.spawn(callback, self, unpack(self._values, 1, self._valuesLength))
			end

			if Promise.TEST then
				return
			end

			warn(message)
		end)()
	else
		for _, callback in ipairs(self._queuedReject) do
			coroutine.wrap(callback)(...)
		end
	end

	self:_finalize()
end

function Promise.prototype:_finalize()
	for _, callback in ipairs(self._queuedFinally) do
		coroutine.wrap(callback)(self._status)
	end

	self._queuedFinally = nil
	self._queuedReject = nil
	self._queuedResolve = nil

	if not Promise.TEST then
		self._parent = nil
		self._consumers = nil
	end

	task.defer(coroutine.close, self._thread)
end

function Promise.prototype:now(rejectionValue)
	local traceback = debug.traceback(nil, 2)
	if self._status == Promise.Status.Resolved then
		return self:_andThen(traceback, function(...)
			return ...
		end)
	end
	return Promise.reject(rejectionValue == nil and Error.new({
		kind = Error.Kind.NotResolvedInTime,
		error = "This Promise was not resolved in time for :now()",
		context = ":now() was called at:\n\n" .. traceback,
	}) or rejectionValue)
end

function Promise.retry(callback, times, ...)
	assert(isCallable(callback), "Parameter #1 to Promise.retry must be a function") -- inferred equivalent call
	assert(type(times) == "number", "Parameter #2 to Promise.retry must be a number")

	local args = { ... }
	local length = select("#", ...)

	return Promise.resolve(callback(...)):catch(function(...)
		if times > 0 then
			return Promise.retry(callback, times - 1, unpack(args, 1, length))
		end
		return Promise.reject(...)
	end)
end

function Promise.retryWithDelay(callback, times, seconds, ...)
	assert(isCallable(callback), "Parameter #1 to Promise.retry must be a function") -- inferred equivalent call
	assert(type(times) == "number", "Parameter #2 (times) to Promise.retry must be a number")
	assert(type(seconds) == "number", "Parameter #3 (seconds) to Promise.retry must be a number")

	local args = { ... }
	local length = select("#", ...)

	return Promise.resolve(callback(...)):catch(function(...)
		if times > 0 then
			Promise.delay(seconds):await()

			return Promise.retryWithDelay(callback, times - 1, seconds, unpack(args, 1, length))
		end
		return Promise.reject(...)
	end)
end

function Promise.fromEvent(event, predicate)
	predicate = predicate or function(): boolean
		return true
	end

	return Promise._new(debug.traceback(nil, 2), function(resolve, _, onCancel)
		local connection
		local shouldDisconnect = false

		local function disconnect() -- 1 equivalent call inferred from this helper
			connection:Disconnect()
			connection = nil
		end

		connection = event:Connect(function(...)
			local callbackValue = predicate(...)

			if callbackValue == true then
				resolve(...)

				if connection then
					disconnect() -- inferred equivalent call
				else
					shouldDisconnect = true
				end
			elseif type(callbackValue) ~= "boolean" then
				error("Promise.fromEvent predicate should always return a boolean")
			end
		end)

		if shouldDisconnect and connection then
			return disconnect()
		end

		onCancel(disconnect)
	end)
end

function Promise.onUnhandledRejection(callback)
	table.insert(Promise._unhandledRejectionCallbacks, callback)

	return function()
		local index = table.find(Promise._unhandledRejectionCallbacks, callback)

		if index then
			table.remove(Promise._unhandledRejectionCallbacks, index)
		end
	end
end

return Promise