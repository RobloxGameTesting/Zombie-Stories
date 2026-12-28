local TableKit = {}

local function deepCopyInner(list, dict)
	if typeof(list) ~= "table" then
		return list
	end

	local entry = dict[list]
	if entry then
		return entry
	end

	local result = table.create(#list)
	dict[list] = result

	for k, item in list do
		local key = deepCopyInner(k, dict)
		result[key] = deepCopyInner(item, dict)
	end

	local metatable = getmetatable(list)
	if metatable ~= nil then
		setmetatable(result, deepCopyInner(metatable, dict))
	end

	if table.isfrozen and table.isfrozen(list) then
		table.freeze(result)
	end

	return result
end

function TableKit.DeepCopy(item)
	return deepCopyInner(item, {})
end

function TableKit.MergeDictionary(p, items)
	local clone = table.clone(p)

	for k, item in items do
		clone[k] = item
	end

	return clone
end

function TableKit.Keys(items)
	local keys = {}

	for key, _ in items do
		table.insert(keys, key)
	end

	return keys
end

function TableKit.Values(items)
	local result = {}

	for _, item in items do
		table.insert(result, item)
	end

	return result
end

function TableKit.MergeArray(p, items)
	local clone = table.clone(p)

	for _, item in items do
		table.insert(clone, item)
	end

	return clone
end

function TableKit.Reconcile(item, items)
	local clone = table.clone(item)

	for k, item2 in items do
		if clone[k] == nil then
			if typeof(item2) == "table" then
				clone[k] = TableKit.DeepCopy(item2)
			else
				clone[k] = item2
			end
		elseif typeof(items[k]) == "table" then
			if typeof(item2) == "table" then
				clone[k] = TableKit.Reconcile(item2, items[k])
			else
				clone[k] = TableKit.DeepCopy(items[k])
			end
		end
	end

	return clone
end

function TableKit.IsArray(list): boolean
	local count = 0
	for _, _ in list do
		count += 1
	end
	return count == #list
end

function TableKit.IsDictionary(list): boolean
	return not TableKit.IsArray(list)
end

function TableKit.ToString(items)
	local str = ""
	for k, item in items do
		local text = tostring(k)
		local text2 = tostring(item)

		local text3 = string.format("[%*]: %*\n", text, text2)
		str ..= text3
	end
	return str
end

function TableKit.From(value)
	if typeof(value) == "string" then
		local chars = {}
		for i = 1, string.len(value) do
			table.insert(chars, string.sub(value, i, i))
		end
		return chars
	elseif typeof(value) == "Color3" then
		return { value.R, value.G, value.B }
	elseif typeof(value) == "Vector2" then
		return { value.X, value.Y }
	elseif typeof(value) == "Vector3" then
		return { value.X, value.Y, value.Z }
	elseif typeof(value) == "NumberSequence" then
		return value.Keypoints
	elseif typeof(value) == "Vector3int16" then
		return { value.X, value.Y, value.Z }
	elseif typeof(value) == "Vector2int16" then
		return { value.X, value.Y }
	end
	return { value }
end

function TableKit.Filter(items, callback)
	local clone = table.clone(items)

	for index, item in items do
		if callback(item) then
			table.remove(clone, index)
		end
	end

	return clone
end

function TableKit.Some(tbl, callback): boolean
	for _, item in tbl do
		if callback(item) == true then
			return true
		end
	end
	return false
end

function TableKit.IsFlat(items): boolean
	for _, item in items do
		if typeof(item) == "table" then
			return false
		end
	end
	return true
end

function TableKit.Every(items, callback)
	for k, item in items do
		if not callback(item) then
			return false, k
		end
	end
	return true
end

function TableKit.HasKey(items, p): boolean
	for k, _ in items do
		if k == p then
			return true
		end
	end
	return false
end

function TableKit.HasValue(items, value): boolean
	for _, item in items do
		if item == value then
			return true
		end
	end
	return false
end

function TableKit.IsEmpty(items): boolean
	return next(items) == nil
end

return TableKit