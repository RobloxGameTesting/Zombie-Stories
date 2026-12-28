local loaded = require(script.Parent.loader).load(script)

local Subscription = loaded("Subscription")

local Observable = {}
Observable.ClassName = "Observable"
Observable.__index = Observable

function Observable.isObservable(instance): boolean
	return type(instance) == "table" and instance.ClassName == "Observable"
end

function Observable.new(onSubscribe)
	assert(type(onSubscribe) == "function", "Bad onSubscribe")

	return setmetatable({
		_source = "",
		_onSubscribe = onSubscribe,
	}, Observable)
end

function Observable.Pipe(p, transformers)
	assert(type(transformers) == "table", "Bad transformers")

	local v = p
	for _, transformer in pairs(transformers) do
		assert(type(transformer) == "function", "Bad transformer")
		v = transformer(v)
		assert(Observable.isObservable(v))
	end

	return v
end

function Observable:Subscribe(p, p2, p3)
	local subscription = Subscription.new(p, p2, p3)
	local result = self._onSubscribe(subscription)

	if result then
		subscription:_giveCleanup(result)
	end

	return subscription
end

return Observable