local Set = {}

function Set.union(a, b)
	local result = {}
	for k, _ in pairs(a) do
		result[k] = true
	end
	for k, _ in pairs(b) do
		result[k] = true
	end
	return result
end

function Set.unionUpdate(self, items)
	for k, _ in pairs(items) do
		self[k] = true
	end
end

function Set.intersection(items, dict)
	local result = {}
	for k, _ in pairs(items) do
		if dict[k] ~= nil then
			result[k] = true
		end
	end
	return result
end

function Set.copy(items)
	local result = {}
	for k, _ in pairs(items) do
		result[k] = true
	end
	return result
end

function Set.fromTableValue(items)
	local result = {}

	for _, item in pairs(items) do
		result[item] = true
	end

	return result
end

Set.fromList = Set.fromTableValue

function Set.toList(items)
	local list = {}

	for k, _ in pairs(items) do
		table.insert(list, k)
	end

	return list
end

function Set.differenceUpdate(self, items)
	for k, _ in pairs(items) do
		self[k] = nil
	end
end

function Set.difference(a, b)
	local result = {}
	for k, _ in pairs(a) do
		result[k] = true
	end
	for k, _ in pairs(b) do
		result[k] = nil
	end
	return result
end

return Set