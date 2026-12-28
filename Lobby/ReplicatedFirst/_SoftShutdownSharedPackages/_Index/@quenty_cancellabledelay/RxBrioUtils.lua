local loaded = require(script.Parent.loader).load(script)

local Brio = loaded("Brio")
local BrioUtils = loaded("BrioUtils")
local Maid = loaded("Maid")
local Observable = loaded("Observable")
local Rx = loaded("Rx")

local RxBrioUtils = {}

function RxBrioUtils.toBrio()
	return Rx.map(function(value)
		if Brio.isBrio(value) then
			return value
		end

		return Brio.new(value)
	end)
end

function RxBrioUtils.completeOnDeath(object, object2)
	assert(Brio.isBrio(object))
	assert(Observable.isObservable(object2))

	return Observable.new(function(resolve)
		if object:IsDead() then
			resolve:Complete()
			return
		end

		local maid = object:ToMaid()

		maid:GiveTask(function()
			resolve:Complete()
		end)
		maid:GiveTask(object2:Subscribe(resolve:GetFireFailComplete()))

		return maid
	end)
end

function RxBrioUtils.emitWhileAllDead(p)
	return function(object)
		return Observable.new(function(resolve)
			local maid = Maid.new()

			local flag = true
			maid:GiveTask(function()
				flag = false
			end)
			local list = {}
			local flag2 = false

			local function updateBrios() -- 3 equivalent calls inferred from this helper
				if not flag then
					return
				end

				list = BrioUtils.aliveOnly(list)
				if next(list) then
					maid._lastBrio = nil
				else
					local brio = Brio.new(p)
					maid._lastBrio = brio
					resolve:Fire(brio)
				end

				flag2 = true
			end

			local function handleNewBrio(object)
				if object:IsDead() then
					return
				end

				local maid2 = Maid.new()
				maid[maid2] = maid2

				maid2:GiveTask(function()
					maid[maid2] = nil
					updateBrios() -- inferred equivalent call
				end)
				maid2:GiveTask(object:GetDiedSignal():Connect(function()
					maid[maid2] = nil
				end))

				table.insert(list, object)
				updateBrios() -- inferred equivalent call
			end

			maid:GiveTask(object:Subscribe(
				function(object)
					if not Brio.isBrio(object) then
						warn(("[RxBrioUtils.emitWhileAllDead] - Not a brio, %q"):format(tostring(object)))
						maid._lastBrio = nil
						resolve:Fail("Not a brio")
						return
					end

					handleNewBrio(object)
				end,
				function(...)
					resolve:Fail(...)
				end,
				function(...)
					resolve:Complete(...)
				end
			))

			if not flag2 then
				updateBrios() -- inferred equivalent call
			end

			return maid
		end)
	end
end

function RxBrioUtils.reduceToAliveList(selectFromBrio)
	assert(type(selectFromBrio) == "function" or selectFromBrio == nil, "Bad selectFromBrio")

	return function(object)
		return Observable.new(function(resolve)
			local maid = Maid.new()

			local flag = true
			maid:GiveTask(function()
				flag = false
			end)
			local list = {}
			local flag2 = false

			local function updateBrios()
				if not flag then
					return
				end

				list = BrioUtils.aliveOnly(list)
				local list2 = {}
				if selectFromBrio then
					for _, item in pairs(list) do
						local result = selectFromBrio(item:GetValue())
						assert(result ~= nil, "Bad value")

						table.insert(list2, result)
					end
				else
					for _, item in pairs(list) do
						local value = item:GetValue()
						assert(value ~= nil, "Bad value")

						table.insert(list2, value)
					end
				end

				local lastBrio = BrioUtils.first(list, list2)
				maid._lastBrio = lastBrio

				flag2 = true
				resolve:Fire(lastBrio)
			end

			local function handleNewBrio(object)
				if object:IsDead() then
					return
				end

				local maid2 = Maid.new()
				maid[maid2] = maid2

				maid2:GiveTask(function()
					maid[maid2] = nil
					updateBrios()
				end)
				maid2:GiveTask(object:GetDiedSignal():Connect(function()
					maid[maid2] = nil
				end))

				table.insert(list, object)
				updateBrios()
			end

			maid:GiveTask(object:Subscribe(
				function(object)
					if not Brio.isBrio(object) then
						warn(("[RxBrioUtils.mergeToAliveList] - Not a brio, %q"):format(tostring(object)))
						maid._lastBrio = nil
						resolve:Fail("Not a brio")
						return
					end

					handleNewBrio(object)
				end,
				function(...)
					resolve:Fail(...)
				end,
				function(...)
					resolve:Complete(...)
				end
			))

			if not flag2 then
				updateBrios()
			end

			return maid
		end)
	end
end

function RxBrioUtils.reemitLastBrioOnDeath()
	return function(object)
		return Observable.new(function(resolve)
			local maid = Maid.new()

			maid:GiveTask(object:Subscribe(
				function(object)
					maid._conn = nil

					if not Brio.isBrio(object) then
						warn(("[RxBrioUtils.reemitLastBrioOnDeath] - Not a brio, %q"):format(tostring(object)))
						resolve:Fail("Not a brio")
						return
					end

					if object:IsDead() then
						resolve:Fire(object)
						return
					end

					maid._conn = object:GetDiedSignal():Connect(function()
						resolve:Fire(object)
					end)

					resolve:Fire(object)
				end,
				function(...)
					resolve:Fail(...)
				end,
				function(...)
					resolve:Complete(...)
				end
			))
			return maid
		end)
	end
end

function RxBrioUtils.where(predicate)
	assert(type(predicate) == "function", "Bad predicate")
	return function(object)
		return Observable.new(function(resolve)
			local maid = Maid.new()

			maid:GiveTask(object:Subscribe(function(object)
				assert(Brio.isBrio(object), "Not a brio")
				if object:IsDead() then
					return
				end

				if predicate(object:GetValue()) then
					resolve:Fire(object)
				end
			end, resolve:GetFailComplete()))

			return maid
		end)
	end
end

RxBrioUtils.filter = RxBrioUtils.where

function RxBrioUtils.combineLatest(observables)
	assert(type(observables) == "table", "Bad observables")

	warn("[RxBrioUtils.combineLatest] - Deprecated since 3.6.0. Use RxBrioUtils.flatCombineLatest")

	return Rx.combineLatest(observables)
		:Pipe({
			Rx.map(BrioUtils.flatten),
			RxBrioUtils.onlyLastBrioSurvives(),
		})
end

function RxBrioUtils.flatMap(project, p)
	assert(type(project) == "function", "Bad project")

	warn("[RxBrioUtils.flatMap] - Deprecated since 3.6.0. Use RxBrioUtils.flatMapBrio")

	return Rx.flatMap(RxBrioUtils.mapBrio(project), p)
end

function RxBrioUtils.flatMapBrio(project)
	return Rx.flatMap(RxBrioUtils.mapBrioBrio(project))
end

function RxBrioUtils.switchMap(project)
	assert(type(project) == "function", "Bad project")

	warn("[RxBrioUtils.switchMap] - Deprecated since 3.6.0. Use RxBrioUtils.switchMapBrio")

	return Rx.switchMap(RxBrioUtils.mapBrio(project))
end

function RxBrioUtils.switchMapBrio(project)
	assert(type(project) == "function", "Bad project")

	return Rx.switchMap(RxBrioUtils.mapBrioBrio(project))
end

function RxBrioUtils.flatCombineLatest(observables)
	assert(type(observables) == "table", "Bad observables")

	local dict = {}
	for k, observable in pairs(observables) do
		if Observable.isObservable(observable) then
			dict[k] = RxBrioUtils.flattenToValueAndNil(observable)
		else
			dict[k] = observable
		end
	end

	return Rx.combineLatest(dict)
end

function RxBrioUtils.mapBrio(project)
	assert(type(project) == "function", "Bad project")

	warn("[RxBrioUtils.mapBrio] - Deprecated since 3.6.0. Use RxBrioUtils.mapBrioBrio")

	return function(object)
		assert(Brio.isBrio(object), "Not a brio")

		if object:IsDead() then
			return Rx.EMPTY
		end

		local object2 = project(object:GetValue())
		assert(Observable.isObservable(object2), "Not an observable")

		return RxBrioUtils.completeOnDeath(object, object2)
	end
end

function RxBrioUtils.prepend(...)
	local args = table.pack(...)

	return Rx.map(function(brio)
		assert(Brio.isBrio(brio), "Bad brio")

		return BrioUtils.prepend(brio, table.unpack(args, 1, args.n))
	end)
end

function RxBrioUtils.extend(...)
	local args = table.pack(...)

	return Rx.map(function(brio)
		assert(Brio.isBrio(brio), "Bad brio")

		return BrioUtils.extend(brio, table.unpack(args, 1, args.n))
	end)
end

function RxBrioUtils.map(callback)
	return Rx.map(function(...)
		local count = select("#", ...)
		local list = {}

		local list2

		if count == 1 then
			if Brio.isBrio(...) then
				table.insert(list, (...))
				list2 = (...):GetPackedValues()
			else
				list2 = { [1] = ... }
			end
		else
			list2 = {}
			for k, v in pairs({ ... }) do
				if Brio.isBrio(v) then
					table.insert(list, v)
					list2[k] = v:GetValue()
				else
					list2[k] = v
				end
			end
			list2.n = count
		end

		local v = table.pack(callback(table.unpack(list2, 1, list2.n)))
		local list3 = {}
		for i = 1, v.n do
			local entry = v[i]
			if Brio.isBrio(entry) then
				table.insert(list, entry)
				list3[i] = entry:GetValue()
			else
				list3[i] = entry
			end
		end

		return BrioUtils.first(list, table.unpack(list3, 1, list3.n))
	end)
end

function RxBrioUtils._mapResult(object)
	return function(...)
		local last = select("#", ...)
		if last == 0 then
			return BrioUtils.withOtherValues(object)
		elseif last == 1 then
			if Brio.isBrio(...) then
				return BrioUtils.first({ object, (...) }, (...):GetValue())
			end
			return BrioUtils.withOtherValues(object, ...)
		end

		local list = { object }
		local list2 = {}

		for k, v in pairs({ ... }) do
			if Brio.isBrio(v) then
				table.insert(list, v)
				list2[k] = v:GetValue()
			else
				list2[k] = v
			end
		end

		return BrioUtils.first(list, unpack(list2, 1, last))
	end
end

function RxBrioUtils.mapBrioBrio(project)
	assert(type(project) == "function", "Bad project")

	return function(object)
		assert(Brio.isBrio(object), "Not a brio")

		if object:IsDead() then
			return Rx.EMPTY
		end

		local object2 = project(object:GetValue())
		assert(Observable.isObservable(object2), "Not an observable")

		return RxBrioUtils.completeOnDeath(object, object2):Pipe({ Rx.map(RxBrioUtils._mapResult(object)) })
	end
end

function RxBrioUtils.toEmitOnDeathObservable(object, p)
	if not Brio.isBrio(object) then
		return Rx.of(object)
	end
	return Observable.new(function(resolve)
		if object:IsDead() then
			resolve:Fire(p)
			resolve:Complete()
		else
			resolve:Fire(object:GetValue())
			return object:GetDiedSignal():Connect(function()
				resolve:Fire(p)
				resolve:Complete()
			end)
		end
	end)
end

function RxBrioUtils.mapBrioToEmitOnDeathObservable(p)
	return function(object)
		return RxBrioUtils.toEmitOnDeathObservable(object, p)
	end
end

function RxBrioUtils.emitOnDeath(p)
	return Rx.switchMap(RxBrioUtils.mapBrioToEmitOnDeathObservable(p))
end

RxBrioUtils.flattenToValueAndNil = RxBrioUtils.emitOnDeath(nil)

function RxBrioUtils.onlyLastBrioSurvives()
	return function(object)
		return Observable.new(function(resolve)
			local maid = Maid.new()

			maid:GiveTask(object:Subscribe(function(p)
				if not Brio.isBrio(p) then
					warn(("[RxBrioUtils.onlyLastBrioSurvives] - Not a brio, %q"):format(tostring(p)))
					maid._lastBrio = nil
					resolve:Fail("Not a brio")
					return
				end

				local clone = BrioUtils.clone(p)
				maid._lastBrio = clone

				resolve:Fire(clone)
			end, resolve:GetFailComplete()))

			return maid
		end)
	end
end

RxBrioUtils.switchToBrio = Rx.pipe({
	RxBrioUtils.toBrio(),
	RxBrioUtils.onlyLastBrioSurvives(),
})

return RxBrioUtils