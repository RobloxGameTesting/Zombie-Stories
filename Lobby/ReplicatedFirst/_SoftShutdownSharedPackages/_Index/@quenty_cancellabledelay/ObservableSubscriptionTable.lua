local loaded = require(script.Parent.loader).load(script)

local Observable = loaded("Observable")

local ObservableSubscriptionTable = {}
ObservableSubscriptionTable.ClassName = "ObservableSubscriptionTable"
ObservableSubscriptionTable.__index = ObservableSubscriptionTable

function ObservableSubscriptionTable.new()
	local self = setmetatable({}, ObservableSubscriptionTable)

	self._subMap = {}

	return self
end

function ObservableSubscriptionTable:Fire(key, ...)
	assert(key ~= nil, "Bad key")

	local sub = self._subMap[key]
	if not sub then
		return
	end

	for _, v in pairs(table.clone(sub)) do
		task.spawn(v.Fire, v, ...)
	end
end

function ObservableSubscriptionTable:Complete(key, ...)
	local sub = self._subMap[key]
	if not sub then
		return
	end

	local clone = table.clone(sub)
	self._subMap[key] = nil

	for _, v in pairs(clone) do
		task.spawn(v.Complete, v, ...)
	end
end

function ObservableSubscriptionTable:Observe(key)
	assert(key ~= nil, "Bad key")

	return Observable.new(function(resolve)
		if self._subMap[key] then
			table.insert(self._subMap[key], resolve)
		else
			self._subMap[key] = { resolve }
		end

		return function()
			if not self._subMap[key] then
				return
			end

			local sub = self._subMap[key]
			local index = table.find(sub, resolve)
			if not index then
				return
			end

			table.remove(sub, index)
			if #sub == 0 then
				self._subMap[key] = nil
			end

			if resolve:IsPending() then
				task.spawn(function()
					resolve:Complete()
				end)
			end
		end
	end)
end

function ObservableSubscriptionTable:Destroy()
	while next(self._subMap) do
		local key, value = next(self._subMap)
		self._subMap[key] = nil

		for _, v in pairs(value) do
			if v:IsPending() then
				task.spawn(function()
					v:Complete()
				end)
			end
		end
	end
end

return ObservableSubscriptionTable