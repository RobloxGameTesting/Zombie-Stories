local loaded = require(script.Parent.loader).load(script)

local AccelTween = loaded("AccelTween")
local BlendDefaultProps = loaded("BlendDefaultProps")
local Brio = loaded("Brio")
local Maid = loaded("Maid")
local MaidTaskUtils = loaded("MaidTaskUtils")
local Observable = loaded("Observable")
local Promise = loaded("Promise")
local Rx = loaded("Rx")
local BrioUtils = loaded("BrioUtils")
local RxInstanceUtils = loaded("RxInstanceUtils")
local RxValueBaseUtils = loaded("RxValueBaseUtils")
local Signal = loaded("Signal")
local Spring = loaded("Spring")
local SpringUtils = loaded("SpringUtils")
local StepUtils = loaded("StepUtils")
local ValueBaseUtils = loaded("ValueBaseUtils")
local ValueObject = loaded("ValueObject")
local ValueObjectUtils = loaded("ValueObjectUtils")

local Blend = {}

function Blend.New(className)
	assert(type(className) == "string", "Bad className")

	local blendDefaultProp = BlendDefaultProps[className]

	return function(items)
		return Observable.new(function(resolve)
			local maid = Maid.new()

			local instance = Instance.new(className)
			maid:GiveTask(instance)

			if blendDefaultProp then
				for k, v in pairs(blendDefaultProp) do
					instance[k] = v
				end
			end

			maid:GiveTask(Blend.mount(instance, items))

			resolve:Fire(instance)

			return maid
		end)
	end
end

function Blend.State(p)
	return ValueObject.new(p)
end

function Blend.Dynamic(...)
	return Blend.Computed(...)
		:Pipe({
			Rx.switchMap(function(p, ...)
				if Promise.isPromise(p) then
					return Rx.fromPromise(p)
				elseif Observable.isObservable(p) then
					return p
				end
				return Rx.of(p, ...)
			end),
		})
end

function Blend.Computed(...)
	local args = { ... }
	local count = select("#", ...)
	local arg = args[count]

	assert(type(arg) == "function", "Bad compute")

	local entries = {}
	for i = 1, count - 1 do
		local propertyObservable = Blend.toPropertyObservable(args[i])
		if propertyObservable then
			entries[i] = propertyObservable
		else
			entries[i] = Rx.of(args[i])
		end
	end

	if #entries == 0 then
		return Observable.new(function(resolve)
			resolve:Fire(arg())
		end)
	elseif #entries == 1 then
		return Rx.map(arg)(entries[1])
	end
	return Rx.combineLatest(entries)
		:Pipe({
			Rx.map(function(list)
				return arg(unpack(list, 1, count - 1))
			end),
		})
end

function Blend.OnChange(propertyName)
	assert(type(propertyName) == "string", "Bad propertyName")

	return function(p)
		return RxInstanceUtils.observeProperty(p, propertyName)
	end
end

function Blend.OnEvent(eventName)
	assert(type(eventName) == "string", "Bad eventName")

	return function(byEventName)
		return Rx.fromSignal(byEventName[eventName])
	end
end

function Blend.Attached(callback)
	return function(p)
		return Observable.new(function(resolve)
			local maid = Maid.new()

			local result = callback(p)

			if MaidTaskUtils.isValidTask(result) then
				maid:GiveTask(result)
			end

			resolve:Fire(result)

			return maid
		end)
	end
end

function Blend.ComputedPairs(value, callback)
	local propertyObservable = Blend.toPropertyObservable(value) or Rx.of(value)

	return Observable.new(function(resolve)
		local valuesByKey = {}
		local maid = Maid.new()

		local maid2 = Maid.new()
		maid:GiveTask(maid2)

		maid:GiveTask(propertyObservable:Subscribe(function(items)
			assert(type(items) == "table", "Bad value emitted from source")

			local set = {}
			for k, _ in pairs(valuesByKey) do
				set[k] = true
			end

			for k, item in pairs(items) do
				set[k] = nil

				if valuesByKey[k] ~= item then
					local maid = Maid.new()
					local result = callback(k, item, maid)

					local brio = Brio.new(result)
					maid:GiveTask(brio)

					resolve:Fire(brio)

					maid2[k] = maid
					valuesByKey[k] = item
				end
			end

			for k, _ in pairs(set) do
				maid2[k] = nil
				valuesByKey[k] = nil
			end
		end), resolve:GetFailComplete())

		return maid
	end)
end

function Blend.AccelTween(value, value2)
	local propertyObservable = Blend.toPropertyObservable(value) or Rx.of(value)
	local numberObservable = Blend.toNumberObservable(value2)

	local function createAccelTween(maid, t) -- 1 equivalent call inferred from this helper
		local accelTween = AccelTween.new(t)

		if numberObservable then
			maid:GiveTask(numberObservable:Subscribe(function(value)
				assert(type(value) == "number", "Bad value")
				accelTween.a = value
			end))
		end

		return accelTween
	end

	return Observable.new(function(resolve)
		local v
		local maid = Maid.new()

		local fn, v2 = StepUtils.bindToRenderStep(function(): boolean
			resolve:Fire(v.p)
			return v.rtime > 0
		end)

		maid:GiveTask(v2)
		maid:GiveTask(propertyObservable:Subscribe(function(t)
			v = v or createAccelTween(maid, t) -- inferred equivalent call
			v.t = t
			fn()
		end))

		return maid
	end)
end

function Blend.Spring(value, value2, value3)
	local propertyObservable = Blend.toPropertyObservable(value) or Rx.of(value)
	local numberObservable = Blend.toNumberObservable(value2)
	local numberObservable2 = Blend.toNumberObservable(value3)

	local function createSpring(maid, linearIfNeeded)
		local spring = Spring.new(linearIfNeeded)

		if numberObservable then
			maid:GiveTask(numberObservable:Subscribe(function(value)
				assert(type(value) == "number", "Bad value")
				spring.Speed = value
			end))
		end

		if numberObservable2 then
			maid:GiveTask(numberObservable2:Subscribe(function(value)
				assert(type(value) == "number", "Bad value")

				spring.Damper = value
			end))
		end

		return spring
	end

	return Observable.new(function(resolve)
		local v
		local maid = Maid.new()

		local fn, v2 = StepUtils.bindToRenderStep(function()
			local animating, v2 = SpringUtils.animating(v)
			resolve:Fire(SpringUtils.fromLinearIfNeeded(v2))
			return animating
		end)

		maid:GiveTask(v2)
		maid:GiveTask(propertyObservable:Subscribe(function(p)
			if p then
				local linearIfNeeded = SpringUtils.toLinearIfNeeded(p)
				v = v or createSpring(maid, linearIfNeeded)
				v.t = SpringUtils.toLinearIfNeeded(p)
				fn()
			else
				warn("Got nil value from emitted source")
			end
		end))

		return maid
	end)
end

function Blend.toPropertyObservable(value)
	if Observable.isObservable(value) then
		return value
	elseif typeof(value) == "Instance" then
		if ValueBaseUtils.isValueBase(value) then
			return RxValueBaseUtils.observeValue(value)
		end
	elseif type(value) == "table" then
		if ValueObject.isValueObject(value) then
			return ValueObjectUtils.observeValue(value)
		elseif Promise.isPromise(value) then
			return Rx.fromPromise(value)
		end
	end

	return nil
end

function Blend.toNumberObservable(value)
	if type(value) == "number" then
		return Rx.of(value)
	end
	return Blend.toPropertyObservable(value)
end

function Blend.toEventObservable(p)
	if Observable.isObservable(p) then
		return p
	elseif typeof(p) == "RBXScriptSignal" or Signal.isSignal(p) then
		return Rx.fromSignal(p)
	end
	return nil
end

function Blend.toEventHandler(value)
	if type(value) == "function" then
		return value
	elseif typeof(value) == "Instance" then
		if ValueBaseUtils.isValueBase(value) then
			return function(value2)
				value.Value = value2
			end
		end
	elseif type(value) == "table" then
		if Signal.isSignal(value) then
			return function(...)
				value:Fire(...)
			end
		elseif value.ClassName == "ValueObject" then
			return function(value2)
				value.Value = value2
			end
		end
	end

	return nil
end

function Blend.Children(parent, value)
	assert(typeof(parent) == "Instance", "Bad parent")

	local result = Blend._observeChildren(value)
	if result then
		return result:Pipe({
			Rx.tap(function(p)
				p.Parent = parent
			end),
		})
	end
	return Rx.EMPTY
end

function Blend.Instance(value)
	return Observable.new(function(resolve)
		resolve:Fire(value)
	end)
end

function Blend.Single(object)
	return Observable.new(function(resolve)
		local maid = Maid.new()

		maid:GiveTask(object:Subscribe(function(p)
			if Brio.isBrio(p) then
				local clone = BrioUtils.clone(p)
				maid._current = clone
				resolve:Fire(clone)
				return clone
			end

			local brio = Brio.new(p)
			maid._current = brio
			resolve:Fire(brio)

			return brio
		end))

		return maid
	end)
end

function Blend._observeChildren(value)
	if typeof(value) == "Instance" then
		return Observable.new(function(resolve)
			resolve:Fire(value)

			return value
		end)
	end

	if ValueObject.isValueObject(value) then
		return Observable.new(function(resolve)
			local maid = Maid.new()

			local function update()
				local current = value.Value
				if typeof(current) == "Instance" then
					maid._current = current
					resolve:Fire(current)
					return
				end

				local result = Blend._observeChildren(current)
				if result then
					maid._current = nil

					local flag = false
					local current2
					current2 = result:Subscribe(function(p)
						resolve:Fire(p)
					end, function(...)
						resolve:Fail(...)
					end, function()
						flag = true

						if maid._current == current2 then
							maid._current = nil
						end
					end)

					if flag then
						if current2 then
							MaidTaskUtils.doCleanup(current2)
						end
					else
						maid._current = current2
					end

					return
				end

				maid._current = nil
			end
			maid:GiveTask(value.Changed:Connect(update))
			update()

			return maid
		end)
	end

	if Brio.isBrio(value) then
		return Observable.new(function(resolve)
			if value:IsDead() then
				return nil
			end

			local value2 = value:GetValue()
			if typeof(value2) == "Instance" then
				local maid = value:ToMaid()
				maid:GiveTask(value2)
				resolve:Fire(value2)

				return maid
			end

			local result = Blend._observeChildren(value2)
			if result then
				local maid = value:ToMaid()

				maid:GiveTask(result:Subscribe(function(p)
					resolve:Fire(p)
				end, function(...)
					resolve:Fail(...)
				end, function()
					maid:DoCleaning()
				end))

				return maid
			end

			warn(("Unknown type in brio %q"):format(typeof(value2)))
			return nil
		end)
	end

	if Promise.isPromise(value) then
		value = Rx.fromPromise(value)
	end

	if Signal.isSignal(value) or typeof(value) == "RBXScriptSignal" then
		value = Rx.fromSignal(value)
	end

	if Observable.isObservable(value) then
		return Observable.new(function(resolve)
			local maid = Maid.new()

			maid:GiveTask(value:Subscribe(function(instance)
				if typeof(instance) == "Instance" then
					maid:GiveTask(instance)
					resolve:Fire(instance)
					return
				end

				local result = Blend._observeChildren(instance)

				if result then
					local maid2 = Maid.new()

					maid2:GiveTask(result:Subscribe(function(p)
						resolve:Fire(p)
					end, function(...)
						maid2:DoCleaning()
						resolve:Fail(...)
					end, function()
						maid2:DoCleaning()
					end))

					maid2:GiveTask(function()
						maid[maid2] = nil
					end)
					maid[maid2] = maid2
				else
					warn(("Failed to convert %q into children"):format(tostring(instance)))
				end
			end, function(...)
				resolve:Fire(...)
			end, function() end))

			return maid
		end)
	end

	if type(value) == "table" and not getmetatable(value) then
		local list = {}
		for k, value2 in pairs(value) do
			local result = Blend._observeChildren(value2)
			if result then
				table.insert(list, result)
			else
				warn(("Failed to convert [%s] %q into children"):format(tostring(k), tostring(value2)))
			end
		end

		if next(list) then
			return Rx.merge(list)
		end
		return nil
	end

	return nil
end

function Blend.mount(instance, items)
	local maid = Maid.new()

	local foundItem
	local list = {}

	for k, item in pairs(items) do
		if type(k) == "string" then
			if k == "Parent" then
				foundItem = item
			else
				local propertyObservable = Blend.toPropertyObservable(item)
				if propertyObservable then
					maid:GiveTask(propertyObservable:Subscribe(function(p)
						task.spawn(function()
							instance[k] = p
						end)
					end))
				else
					task.spawn(function()
						instance[k] = item
					end)
				end
			end
		elseif type(k) == "function" then
			local eventObservable = Blend.toEventObservable(k(instance, item))

			if Observable.isObservable(eventObservable) then
				table.insert(list, { eventObservable, item })
			else
				warn(("Unable to apply event listener %q"):format(tostring(k)))
			end
		else
			warn(("Unable to apply property %q"):format(tostring(k)))
		end
	end

	for _, item in pairs(list) do
		maid:GiveTask(item[1]:Subscribe(Blend.toEventHandler(item[2])))
	end

	if foundItem then
		local propertyObservable = Blend.toPropertyObservable(foundItem)
		if propertyObservable then
			maid:GiveTask(propertyObservable:Subscribe(function(parent)
				instance.Parent = parent
			end))
		else
			instance.Parent = foundItem
		end
	end

	return maid
end

return Blend