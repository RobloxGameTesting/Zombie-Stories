local loaded = require(script.Parent.loader).load(script)

local Maid = loaded("Maid")
local Observable = loaded("Observable")
local Promise = loaded("Promise")
local Symbol = loaded("Symbol")
local Table = loaded("Table")
local ThrottledFunction = loaded("ThrottledFunction")
local fn = loaded("cancellableDelay")
local CancelToken = loaded("CancelToken")

local result = Symbol.named("unsetValue")

local Rx = {
	EMPTY = Observable.new(function(resolve)
		resolve:Complete()
	end),
	NEVER = Observable.new(function(_) end),
}

function Rx.pipe(transformers)
	assert(type(transformers) == "table", "Bad transformers")
	for k, transformer in pairs(transformers) do
		if type(transformer) ~= "function" then
			error(("[Rx.pipe] Bad pipe value of type %q at index %q, expected function"):format(
				type(transformer),
				tostring(k)
			))
		end
	end

	return function(source)
		assert(source, "Bad source")

		local currentSource = source
		for k, transformer in pairs(transformers) do
			currentSource = transformer(currentSource)

			if type(currentSource) ~= "table" or currentSource.ClassName ~= "Observable" then
				error(("[Rx.pipe] - Failed to transform %q in pipe, made %q (%s)"):format(
					tostring(k),
					tostring(currentSource),
					tostring(type(currentSource) == "table" and currentSource.ClassName or "")
				))
			end
		end

		return currentSource
	end
end

function Rx.of(...)
	local args = table.pack(...)

	return Observable.new(function(resolve)
		for i = 1, args.n do
			resolve:Fire(args[i])
		end

		resolve:Complete()
	end)
end

function Rx.from(list)
	if Promise.isPromise(list) then
		return Rx.fromPromise(list)
	elseif type(list) == "table" then
		return Rx.of(unpack(list))
	end

	error("[Rx.from] - cannot convert")
end

function Rx.toPromise(object, object2)
	local maid = Maid.new()

	local cancelToken = CancelToken.new(function(onCancelled)
		maid:GiveTask(onCancelled)
		if object2 then
			if object2:IsCancelled() then
				onCancelled()
			else
				maid:GiveTask(object2.Cancelled:Connect(onCancelled))
			end
		end
	end)

	local promise = Promise.new(function(resolve, reject)
		if cancelToken:IsCancelled() then
			reject()
			return
		end

		maid:GiveTask(cancelToken.Cancelled:Connect(function()
			reject()
		end))

		maid:GiveTask(object:Subscribe(resolve, reject, reject))
	end)

	promise:Finally(function()
		maid:DoCleaning()
	end)

	return promise
end

function Rx.merge(observables)
	assert(type(observables) == "table", "Bad observables")

	for _, observable in pairs(observables) do
		assert(Observable.isObservable(observable), "Not an observable")
	end

	return Observable.new(function(resolve)
		local maid = Maid.new()

		for _, observable in pairs(observables) do
			maid:GiveTask(observable:Subscribe(resolve:GetFireFailComplete()))
		end

		return maid
	end)
end

function Rx.fromSignal(object)
	return Observable.new(function(resolve)
		return object:Connect(function(...)
			resolve:Fire(...)
		end)
	end)
end

function Rx.fromPromise(object)
	assert(Promise.isPromise(object))

	return Observable.new(function(resolve)
		if object:IsFulfilled() then
			resolve:Fire(object:Wait())
			resolve:Complete()
			return nil
		end

		local maid = Maid.new()

		local flag = true
		maid:GiveTask(function()
			flag = false
		end)

		object:Then(
			function(...)
				if flag then
					resolve:Fire(...)
					resolve:Complete()
				end
			end,
			function(...)
				if flag then
					resolve:Fail(...)
					resolve:Complete()
				end
			end
		)
		return maid
	end)
end

function Rx.tap(onFire, onError, onComplete)
	assert(type(onFire) == "function" or onFire == nil, "Bad onFire")
	assert(type(onError) == "function" or onError == nil, "Bad onError")
	assert(type(onComplete) == "function" or onComplete == nil, "Bad onComplete")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			return observable:Subscribe(
				function(...)
					if onFire then
						onFire(...)
					end
					if resolve:IsPending() then
						resolve:Fire(...)
					end
				end,
				function(...)
					if onError then
						onError(...)
					end
					resolve:Error(...)
				end,
				function(...)
					if onComplete then
						onComplete(...)
					end
					resolve:Complete(...)
				end
			)
		end)
	end
end

function Rx.start(callback)
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			resolve:Fire(callback())

			return observable:Subscribe(resolve:GetFireFailComplete())
		end)
	end
end

function Rx.startFrom(callback)
	assert(type(callback) == "function", "Bad callback")
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			for _, v in pairs(callback()) do
				resolve:Fire(v)
			end

			return observable:Subscribe(resolve:GetFireFailComplete())
		end)
	end
end

function Rx.startWith(values)
	assert(type(values) == "table", "Bad values")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			for _, value in pairs(values) do
				resolve:Fire(value)
			end

			return observable:Subscribe(resolve:GetFireFailComplete())
		end)
	end
end

function Rx.defaultsTo(p)
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			local flag = false

			maid:GiveTask(observable:Subscribe(
				function(...)
					flag = true
					resolve:Fire(...)
				end,
				resolve:GetFailComplete()
			))
			if not flag then
				resolve:Fire(p)
			end

			return maid
		end)
	end
end

Rx.defaultsToNil = Rx.defaultsTo(nil)

function Rx.endWith(items)
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			maid:GiveTask(observable:Subscribe(
				function(...)
					resolve:Fire(...)
				end,
				function(...)
					for _, item in pairs(items) do
						resolve:Fire(item)
					end
					resolve:Fail(...)
				end
			), function()
				for _, item in pairs(items) do
					resolve:Fire(item)
				end
				resolve:Complete()
			end)

			return maid
		end)
	end
end

function Rx.where(callback)
	assert(type(callback) == "function", "Bad predicate callback")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			return observable:Subscribe(
				function(...)
					if callback(...) then
						resolve:Fire(...)
					end
				end,
				resolve:GetFailComplete()
			)
		end)
	end
end

function Rx.distinct()
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local v = result

			return observable:Subscribe(
				function(p)
					if v == p then
						return
					end

					v = p
					resolve:Fire(v)
				end,
				resolve:GetFailComplete()
			)
		end)
	end
end

function Rx.mapTo(...)
	local args = table.pack(...)
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			return observable:Subscribe(function()
				resolve:Fire(table.unpack(args, 1, args.n))
			end, resolve:GetFailComplete())
		end)
	end
end

function Rx.map(callback)
	assert(type(callback) == "function", "Bad project callback")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			return observable:Subscribe(function(...)
				resolve:Fire(callback(...))
			end, resolve:GetFailComplete())
		end)
	end
end

function Rx.mergeAll()
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			local count = 0
			local flag = false

			maid:GiveTask(observable:Subscribe(
				function(object)
					assert(Observable.isObservable(object), "Not an observable")

					count += 1

					local maid2 = Maid.new()

					maid2:GiveTask(
						object:Subscribe(
							function(...)
								resolve:Fire(...)
							end,
							function(...)
								resolve:Fail(...)
							end,
							function()
								maid2:DoCleaning()
								count -= 1
								if count == 0 and flag then
									resolve:Complete()
									maid:DoCleaning()
								end
							end
						)
					)
					local key = maid:GiveTask(maid2)

					maid2:GiveTask(function()
						maid[key] = nil
					end)
				end,
				function(...)
					resolve:Fail(...)
					maid:DoCleaning()
				end,
				function()
					flag = true
					if count == 0 then
						resolve:Complete()
						maid:DoCleaning()
					end
				end
			))
			return maid
		end)
	end
end

function Rx.switchAll()
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()
			local flag = false
			local flag2 = false
			local currentObservable

			maid:GiveTask(function()
				maid._innerSub = nil
				maid._outerSuber = nil
			end)

			maid._outerSuber = observable:Subscribe(
				function(observable)
					assert(Observable.isObservable(observable), "Bad observable")

					flag2 = false
					currentObservable = observable
					maid._innerSub = nil

					maid._innerSub = observable:Subscribe(function(...)
						resolve:Fire(...)
					end, function(...)
						if currentObservable == observable then
							resolve:Fail(...)
						end
					end, function()
						if currentObservable == observable then
							flag2 = true
							if flag2 and flag then
								resolve:Complete()
								maid:DoCleaning()
							end
						end
					end)
				end,
				function(...)
					resolve:Fail(...)
					maid:DoCleaning()
				end,
				function()
					flag = true
					if flag2 and flag then
						resolve:Complete()
						maid:DoCleaning()
					end
				end
			)
			return maid
		end)
	end
end

function Rx.flatMap(project, callback)
	assert(type(project) == "function", "Bad project")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			local count = 0
			local flag = false

			maid:GiveTask(observable:Subscribe(
				function(...)
					local v = ...

					local result = project(...)
					assert(Observable.isObservable(result), "Bad observable from project")

					count += 1

					local maid2 = Maid.new()

					maid2:GiveTask(
						result:Subscribe(
							function(...)
								if callback then
									resolve:Fire(callback(v, ...))
								else
									resolve:Fire(...)
								end
							end,
							function(...)
								resolve:Fail(...)
							end,
							function()
								maid2:DoCleaning()
								count -= 1
								if count == 0 and flag then
									resolve:Complete()
									maid:DoCleaning()
								end
							end
						)
					)
					local key = maid:GiveTask(maid2)

					maid2:GiveTask(function()
						maid[key] = nil
					end)
				end,
				function(...)
					resolve:Fail(...)
					maid:DoCleaning()
				end,
				function()
					flag = true
					if count == 0 then
						resolve:Complete()
						maid:DoCleaning()
					end
				end
			))
			return maid
		end)
	end
end

function Rx.switchMap(callback)
	return Rx.pipe({
		Rx.map(callback),
		Rx.switchAll(),
	})
end

function Rx.takeUntil(predicate)
	assert(Observable.isObservable(predicate))

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()
			local flag = false

			local function cancel()
				maid:DoCleaning()
				flag = true
			end

			maid:GiveTask(predicate:Subscribe(cancel, cancel, nil))

			if flag then
				maid:DoCleaning()
				return nil
			end

			maid:GiveTask(observable:Subscribe(resolve:GetFireFailComplete()))

			return maid
		end)
	end
end

function Rx.packed(...)
	local args = table.pack(...)

	return Observable.new(function(resolve)
		resolve:Fire(unpack(args, 1, args.n))
		resolve:Complete()
	end)
end

function Rx.unpacked(observable)
	assert(Observable.isObservable(observable), "Bad observable")

	return Observable.new(function(resolve)
		return observable:Subscribe(function(list)
			if type(list) == "table" then
				resolve:Fire(unpack(list))
			else
				warn(("[Rx.unpacked] - Observable didn't return a table got type %q"):format(type(list)))
			end
		end, resolve:GetFailComplete())
	end)
end

function Rx.finalize(finalizerCallback)
	assert(type(finalizerCallback) == "function", "Bad finalizerCallback")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			maid:GiveTask(observable:Subscribe(resolve:GetFireFailComplete()))
			maid:GiveTask(finalizerCallback)

			return maid
		end)
	end
end

function Rx.combineLatestAll()
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local list = {}
			local maid = Maid.new()

			local flag = true
			maid:GiveTask(function()
				flag = false
			end)

			maid:GiveTask(observable:Subscribe(
				function(p)
					assert(Observable.isObservable(p))

					table.insert(list, p)
				end,
				function(...)
					resolve:Fail(...)
				end
			), function()
				if not flag then
					return
				end

				maid:GiveTask(Rx.combineLatest(list))
					:Subscribe(resolve:GetFireFailComplete())
			end)

			return maid
		end)
	end
end

Rx.combineAll = Rx.combineLatestAll

function Rx.catchError(callback)
	assert(type(callback) == "function", "Bad callback")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			local flag = true
			maid:GiveTask(function()
				flag = false
			end)

			maid:GiveTask(observable:Subscribe(
				function(...)
					resolve:Fire(...)
				end,
				function(...)
					if not flag then
						return
					end

					local result = callback(...)
					assert(Observable.isObservable(result), "Bad observable")

					maid:GiveTask(result:Subscribe(resolve:GetFireFailComplete()))
				end,
				function()
					resolve:Complete()
				end
			))
			return maid
		end)
	end
end

function Rx.combineLatest(observables)
	assert(type(observables) == "table", "Bad observables")

	return Observable.new(function(resolve)
		local count = 0

		local dict = {}
		for k, observable in pairs(observables) do
			if Observable.isObservable(observable) then
				count += 1
				dict[k] = result
			else
				dict[k] = observable
			end
		end

		if count == 0 then
			resolve:Fire(dict)
			resolve:Complete()
			return
		end

		local maid = Maid.new()

		local function fireIfAllSet() -- 1 equivalent call inferred from this helper
			for _, v in pairs(dict) do
				if v == result then
					return
				end
			end

			resolve:Fire(Table.copy(dict))
		end

		for k, observable in pairs(observables) do
			if Observable.isObservable(observable) then
				maid:GiveTask(
					observable:Subscribe(
						function(p)
							dict[k] = p
							fireIfAllSet() -- inferred equivalent call
						end,
						function(...)
							count -= 1
							resolve:Fail(...)
						end,
						function()
							count -= 1
							if count == 0 then
								resolve:Complete()
							end
						end
					)
				)
			end
		end
		return maid
	end)
end

function Rx.using(callback, callback2)
	return Observable.new(function(resolve)
		local maid = Maid.new()

		local result = callback()
		maid:GiveTask(result)

		local result2 = callback2(result)
		assert(Observable.isObservable(result2), "Bad observable")

		maid:GiveTask(result2:Subscribe(resolve:GetFireFailComplete()))

		return maid
	end)
end

function Rx.first()
	return Rx.take(1)
end

function Rx.take(number)
	assert(type(number) == "number", "Bad number")
	assert(number > 0, "Bad number")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local count = 0
			local maid = Maid.new()

			maid:GiveTask(observable:Subscribe(function(...)
				if count >= number then
					warn("[Rx.take] - Still getting values past subscription")
					return
				end

				count += 1
				resolve:Fire(...)

				if count >= number then
					resolve:Complete()
				end
			end, resolve:GetFailComplete()))

			return maid
		end)
	end
end

function Rx.skip(toSkip)
	assert(type(toSkip) == "number", "Bad toSkip")
	assert(toSkip > 0, "Bad toSkip")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local count = 0
			local maid = Maid.new()

			maid:GiveTask(observable:Subscribe(function(...)
				if count <= toSkip then
					count += 1
					return
				end

				resolve:Fire(...)
			end, resolve:GetFailComplete()))

			return maid
		end)
	end
end

function Rx.defer(callback)
	return Observable.new(function(resolve)
		local result
		local success, result2 = pcall(function()
			result = callback()
		end)

		if not success then
			resolve:Fail(result2)
			return
		end

		if not Observable.isObservable(result) then
			resolve:Fail("Not an observable")
			return
		end

		return result:Subscribe(resolve:GetFireFailComplete())
	end)
end

function Rx.delay(seconds)
	assert(type(seconds) == "number", "Bad seconds")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			maid:GiveTask(observable:Subscribe(function(...)
				local args = table.pack(...)

				maid[args] = fn(seconds, function()
					maid[args] = nil
					resolve:Fire(table.unpack(args, 1, args.n))
				end)
			end, resolve:GetFailComplete()))

			return maid
		end)
	end
end

function Rx.withLatestFrom(inputObservables)
	assert(inputObservables, "Bad inputObservables")

	for _, inputObservable in pairs(inputObservables) do
		assert(Observable.isObservable(inputObservable), "Bad observable")
	end

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			local list = {}

			for k, inputObservable in pairs(inputObservables) do
				list[k] = result

				maid:GiveTask(inputObservable:Subscribe(function(p)
					list[k] = p
				end, nil, nil))
			end

			maid:GiveTask(observable:Subscribe(function(p)
				for _, item in pairs(list) do
					if item == result then
						return
					end
				end

				resolve:Fire({ p, unpack(list) })
			end, resolve:GetFailComplete()))

			return maid
		end)
	end
end

function Rx.scan(accumulator, p)
	assert(type(accumulator) == "function", "Bad accumulator")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local v = p

			return observable:Subscribe(function(...)
				v = accumulator(v, ...)
				resolve:Fire(v)
			end, resolve:GetFailComplete())
		end)
	end
end

function Rx.throttleTime(duration, throttleConfig)
	assert(type(duration) == "number", "Bad duration")
	assert(type(throttleConfig) == "table" or throttleConfig == nil, "Bad throttleConfig")

	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			local throttledFunction = ThrottledFunction.new(duration, function(...)
				resolve:Fire(...)
			end, throttleConfig)

			maid:GiveTask(throttledFunction)
			maid:GiveTask(observable:Subscribe(function(...)
				throttledFunction:Call(...)
			end, resolve:GetFailComplete()))

			return maid
		end)
	end
end

function Rx.throttleDefer()
	return function(observable)
		assert(Observable.isObservable(observable), "Bad observable")

		return Observable.new(function(resolve)
			local maid = Maid.new()

			local args

			maid:GiveTask(observable:Subscribe(function(...)
				if args then
					args = table.pack(...)
				else
					args = table.pack(...)

					task.defer(function()
						local previousArgs = args
						args = nil

						if resolve:IsPending() then
							resolve:Fire(table.unpack(previousArgs, 1, previousArgs.n))
						end
					end)
				end
			end, resolve:GetFailComplete()))

			return maid
		end)
	end
end

return Rx