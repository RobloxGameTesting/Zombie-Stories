local HolsterCache = {}
HolsterCache.__index = HolsterCache
HolsterCache.MaxModels = 12
HolsterCache.MaxInstances = 2000
HolsterCache.Lifetime = 8

function HolsterCache.new(destroy, clock)
	return setmetatable(
		{ entries = {}, instances = 0, destroy = destroy, clock = clock or os.clock, hits = 0 },
		HolsterCache
	)
end

function HolsterCache:_remove(index, flag)
	local v = table.remove(self.entries, index)
	self.instances -= v.cost
	if flag then
		self.destroy(v.model)
	end
	return v.model
end

function HolsterCache:Prune()
	local clock = self.clock()
	for i = #self.entries, 1, -1 do
		if clock - self.entries[i].at >= HolsterCache.Lifetime then
			self:_remove(i, true)
		end
	end
end

function HolsterCache:Has(id): boolean
	for _, entry in self.entries do
		if entry.id == id and self.clock() - entry.at < HolsterCache.Lifetime then
			return true
		end
	end
	return false
end

function HolsterCache:Take(id)
	self:Prune()
	for i = #self.entries, 1, -1 do
		if self.entries[i].id == id then
			self.hits += 1
			return self:_remove(i, false)
		end
	end
	return nil
end

function HolsterCache:Put(id, model, cost): boolean
	self:Prune()
	if cost > HolsterCache.MaxInstances then
		self.destroy(model)
		return false
	end
	while #self.entries >= HolsterCache.MaxModels or self.instances + cost > HolsterCache.MaxInstances do
		self:_remove(1, true)
	end
	table.insert(self.entries, { id = id, model = model, cost = cost, at = self.clock() })
	self.instances += cost
	return true
end

function HolsterCache:Clear()
	while #self.entries > 0 do
		self:_remove(1, true)
	end
end

return HolsterCache