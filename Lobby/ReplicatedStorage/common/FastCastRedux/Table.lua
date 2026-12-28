local random = Random.new()
local table2 = table
local functions = {}

function functions.contains(list, p): boolean
	return functions.indexOf(list, p) ~= nil
end

function functions.indexOf(list, p)
	local index = table.find(list, p)
	if index then return index end

	return functions.keyOf(list, p)
end

function functions.keyOf(items, value)
	for k, item in pairs(items) do
		if item == value then
			return k
		end
	end
	return nil
end

function functions.insertAndGetIndexOf(self, p)
	self[#self + 1] = p
	return #self
end

function functions.skip(list, p: number)
	return table.move(list, p + 1, #list, 1, table.create(#list - p))
end

function functions.take(p, count)
	return table.move(p, 1, count, 1, table.create(count))
end

function functions.range(p, start, p2)
	return table.move(p, start, p2, 1, table.create(p2 - start + 1))
end

function functions.skipAndTake(p, p2: number, count)
	return table.move(p, p2 + 1, p2 + count, 1, table.create(count))
end

function functions.random(list)
	return list[random:NextInteger(1, #list)]
end

function functions.join(list, list2)
	local list3 = table.create(#list + #list2)
	table.move(list, 1, #list, 1, list3)
	return table.move(list2, 1, #list2, #list + 1, list3)
end

function functions.removeObject(list, p)
	local index = functions.indexOf(list, p)
	if index then
		table.remove(list, index)
	end
end

return setmetatable({}, {
	__index = function(self, key)
		if functions[key] ~= nil then
			return functions[key]
		end
		return table2[key]
	end,

	__newindex = function(self, _, _)
		error("Add new table entries by editing the Module itself.")
	end,
})