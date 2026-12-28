local loaded = require(script.Parent.loader).load(script)

local Brio = loaded("Brio")
local Maid = loaded("Maid")
local Observable = loaded("Observable")
local Rx = loaded("Rx")
local Symbol = loaded("Symbol")

local result = Symbol.named("unsetValue")

local RxInstanceUtils = {}

function RxInstanceUtils.observeProperty(instance, propertyName)
	assert(typeof(instance) == "Instance", "'instance' should be of type Instance")
	assert(type(propertyName) == "string", "'propertyName' should be of type string")

	return Observable.new(function(resolve)
		local maid = Maid.new()

		maid:GiveTask(instance:GetPropertyChangedSignal(propertyName):Connect(function()
			resolve:Fire(instance[propertyName], instance)
		end))
		resolve:Fire(instance[propertyName], instance)

		return maid
	end)
end

function RxInstanceUtils.observeAncestry(instance)
	local fn = Rx.start(function()
		return instance, instance.Parent
	end)

	return fn(Rx.fromSignal(instance.AncestryChanged))
end

function RxInstanceUtils.observeFirstAncestorBrio(instance, className)
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(type(className) == "string", "Bad className")

	return Observable.new(function(resolve)
		local maid = Maid.new()

		local lastFirstAncestorWhichIsA
		local function handleAncestryChanged() -- 1 equivalent call inferred from this helper
			local firstAncestorWhichIsA = instance:FindFirstAncestorWhichIsA(className)

			if firstAncestorWhichIsA then
				if firstAncestorWhichIsA ~= lastFirstAncestorWhichIsA then
					lastFirstAncestorWhichIsA = firstAncestorWhichIsA
					local brio = Brio.new(firstAncestorWhichIsA)
					maid._current = brio
					resolve:Fire(brio)
				end
			elseif lastFirstAncestorWhichIsA then
				maid._current = nil
				lastFirstAncestorWhichIsA = nil
			end
		end

		maid:GiveTask(instance.AncestryChanged:Connect(handleAncestryChanged))
		handleAncestryChanged() -- inferred equivalent call

		return maid
	end)
end

function RxInstanceUtils.observePropertyBrio(instance, propertyName, predicate)
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(type(propertyName) == "string", "Bad propertyName")
	assert(type(predicate) == "function" or predicate == nil, "Bad predicate")

	return Observable.new(function(resolve)
		local maid = Maid.new()
		local v = result

		local function handlePropertyChanged() -- 1 equivalent call inferred from this helper
			local entry = instance[propertyName]

			if v ~= entry then
				v = entry

				if not predicate or predicate(entry) then
					local brio = Brio.new(instance[propertyName])

					maid._lastBrio = brio

					if maid._lastBrio == brio then
						resolve:Fire(brio)
					end
				else
					maid._lastBrio = nil
				end
			end
		end

		maid:GiveTask(instance:GetPropertyChangedSignal(propertyName):Connect(handlePropertyChanged))
		handlePropertyChanged() -- inferred equivalent call

		return maid
	end)
end

function RxInstanceUtils.observeLastNamedChildBrio(parent, className, name)
	assert(typeof(parent) == "Instance", "Bad parent")
	assert(type(className) == "string", "Bad className")
	assert(type(name) == "string", "Bad name")

	return Observable.new(function(resolve)
		local maid = Maid.new()

		local function handleChild(child)
			if not child:IsA(className) then
				return
			end

			local maid2 = Maid.new()

			local function handleNameChanged() -- 1 equivalent call inferred from this helper
				if child.Name == name then
					local brio = Brio.new(child)
					maid2._brio = brio
					maid._lastBrio = brio

					resolve:Fire(brio)
				else
					maid2._brio = nil
				end
			end

			maid2:GiveTask(child:GetPropertyChangedSignal("Name"):Connect(handleNameChanged))
			handleNameChanged() -- inferred equivalent call

			maid[child] = maid2
		end

		maid:GiveTask(parent.ChildAdded:Connect(handleChild))
		maid:GiveTask(parent.ChildRemoved:Connect(function(child)
			maid[child] = nil
		end))

		for _, child in pairs(parent:GetChildren()) do
			handleChild(child)
		end

		return maid
	end)
end

function RxInstanceUtils.observeChildrenOfNameBrio(parent, className, name)
	assert(typeof(parent) == "Instance", "Bad parent")
	assert(type(className) == "string", "Bad className")
	assert(type(name) == "string", "Bad name")

	return Observable.new(function(resolve)
		local maid = Maid.new()

		local function handleChild(child)
			if not child:IsA(className) then
				return
			end

			local maid2 = Maid.new()

			local function handleNameChanged() -- 1 equivalent call inferred from this helper
				if child.Name == name then
					local brio = Brio.new(child)
					maid2._brio = brio

					resolve:Fire(brio)
				else
					maid2._brio = nil
				end
			end

			maid2:GiveTask(child:GetPropertyChangedSignal("Name"):Connect(handleNameChanged))
			handleNameChanged() -- inferred equivalent call

			maid[child] = maid2
		end

		maid:GiveTask(parent.ChildAdded:Connect(handleChild))
		maid:GiveTask(parent.ChildRemoved:Connect(function(child)
			maid[child] = nil
		end))

		for _, child in pairs(parent:GetChildren()) do
			handleChild(child)
		end

		return maid
	end)
end

function RxInstanceUtils.observeChildrenOfClassBrio(parent, className)
	assert(typeof(parent) == "Instance", "Bad parent")
	assert(type(className) == "string", "Bad className")

	return RxInstanceUtils.observeChildrenBrio(parent, function(instance)
		return instance:IsA(className)
	end)
end

function RxInstanceUtils.observeChildrenBrio(parent, predicate)
	assert(typeof(parent) == "Instance", "Bad parent")
	assert(type(predicate) == "function" or predicate == nil, "Bad predicate")

	return Observable.new(function(resolve)
		local maid = Maid.new()

		local function handleChild(child) -- 1 equivalent call inferred from this helper
			if not predicate or predicate(child) then
				local brio = Brio.new(child)
				maid[child] = brio
				resolve:Fire(brio)
			end
		end

		maid:GiveTask(parent.ChildAdded:Connect(handleChild))
		maid:GiveTask(parent.ChildRemoved:Connect(function(child)
			maid[child] = nil
		end))

		for _, child in pairs(parent:GetChildren()) do
			handleChild(child) -- inferred equivalent call
		end

		return maid
	end)
end

function RxInstanceUtils.observeDescendants(parent, predicate)
	assert(typeof(parent) == "Instance", "Bad parent")
	assert(type(predicate) == "function" or predicate == nil, "Bad predicate")

	return Observable.new(function(resolve)
		local maid = Maid.new()
		local descendantSet = {}

		local function handleDescendant(descendant) -- 1 equivalent call inferred from this helper
			if not predicate or predicate(descendant) then
				descendantSet[descendant] = true
				resolve:Fire(descendant, true)
			end
		end

		maid:GiveTask(parent.DescendantAdded:Connect(handleDescendant))
		maid:GiveTask(parent.DescendantRemoving:Connect(function(descendant)
			if descendantSet[descendant] then
				descendantSet[descendant] = nil
				resolve:Fire(descendant, false)
			end
		end))

		for _, descendant in pairs(parent:GetDescendants()) do
			handleDescendant(descendant) -- inferred equivalent call
		end

		return maid
	end)
end

return RxInstanceUtils