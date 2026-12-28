local ModelResidency = {}
ModelResidency.__index = ModelResidency

function ModelResidency.new(maxModels, maxInstances, evict)
	return setmetatable({
		maxModels = maxModels,
		maxInstances = maxInstances,
		evict = evict,
		count = 0,
		instances = 0,
		evictions = 0,
		clock = 0,
		entries = {},
	}, ModelResidency)
end

function ModelResidency:Remove(key)
	local entry = self.entries[key]
	if entry then
		self.count -= 1
		self.instances -= entry.cost
		self.entries[key] = nil
	end
end

function ModelResidency:Touch(instance, key)
	self.clock += 1
	local entry = self.entries[instance]
	if entry then
		entry.age = self.clock
		return
	end
	local cost = #instance:GetDescendants() + 1

	if cost > self.maxInstances then
		self.evictions += 1
		self.evict(instance, key)
		return
	end
	self.count += 1
	self.instances += cost
	self.entries[instance] = { age = self.clock, cost = cost, key = key }
	while self.count > self.maxModels or self.instances > self.maxInstances do
		local foundKey
		local age = math.huge
		for k, entry2 in self.entries do
			if age > entry2.age then
				foundKey = k
				age = entry2.age
			end
		end
		local key2 = self.entries[foundKey].key
		self:Remove(foundKey)
		self.evictions += 1
		self.evict(foundKey, key2)
	end
end

function ModelResidency:Refresh(key)
	local entry = self.entries[key]
	if entry then
		self:Remove(key)
		self:Touch(key, entry.key)
	end
end

function ModelResidency:Status()
	return { models = self.count, instances = self.instances, evictions = self.evictions }
end

return ModelResidency