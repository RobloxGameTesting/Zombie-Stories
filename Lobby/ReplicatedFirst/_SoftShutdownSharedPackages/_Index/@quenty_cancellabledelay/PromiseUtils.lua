local loaded = require(script.Parent.loader).load(script)

local Promise = loaded("Promise")

local PromiseUtils = {}

function PromiseUtils.any(items)
	local promise = Promise.new()

	local function resolve(...)
		promise:Resolve(...)
	end

	local function reject(...)
		promise:Reject(...)
	end

	for _, item in pairs(items) do
		item:Then(resolve, reject)
	end

	return promise
end

function PromiseUtils.all(list)
	if #list == 0 then
		return Promise.resolved()
	elseif #list == 1 then
		return list[1]
	end

	local count = #list
	local promise = Promise.new()
	local list2 = {}
	local v = true

	local function syncronize(key, p) -- 2 equivalent calls inferred from this helper
		return function(p2)
			v = v and p
			list2[key] = p2
			count -= 1
			if count == 0 then
				local key2 = v and "Resolve" or "Reject"
				promise[key2](promise, unpack(list2, 1, #list))
			end
		end
	end

	for k, item in pairs(list) do
		item:Then(syncronize(k, true), syncronize(k, false)) -- inferred equivalent call
	end

	return promise
end

function PromiseUtils.invert(object)
	if object:IsPending() then
		return object:Then(function(...)
			return Promise.rejected(...)
		end, function(...)
			return Promise.resolved(...)
		end)
	end
	local list = { object:GetResults() }
	if list[1] then
		return Promise.rejected(unpack(list, 2))
	end
	return Promise.resolved(unpack(list, 2))
end

function PromiseUtils.fromSignal(object)
	local promise = Promise.new()
	local connection

	promise:Finally(function()
		connection:Disconnect()
		connection = nil
	end)

	connection = object:Connect(function(...)
		promise:Resolve(...)
	end)

	return promise
end

function PromiseUtils.timeout(timeoutTime, fromPromise)
	assert(type(timeoutTime) == "number", "Bad timeoutTime")
	assert(fromPromise, "Bad fromPromise")

	if not fromPromise:IsPending() then
		return fromPromise
	end

	local promise = Promise.new()

	promise:Resolve(fromPromise)

	task.delay(timeoutTime, function()
		promise:Reject()
	end)

	return promise
end

return PromiseUtils