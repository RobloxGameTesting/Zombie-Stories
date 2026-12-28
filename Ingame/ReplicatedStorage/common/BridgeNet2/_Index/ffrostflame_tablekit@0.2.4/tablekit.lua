local Tablekit = {}

function Tablekit.DeepCopy(item)
	local clone = table.clone(item)
	for k, item2 in clone do
		if typeof(item2) == "table" then
			clone[k] = Tablekit.DeepCopy(item2)
		end
	end
	return clone
end

function Tablekit.MergeDictionary(p, items)
	local clone = table.clone(p)

	for k, item in items do
		clone[k] = item
	end

	return clone
end

function Tablekit.Keys(items)
	local keys = {}

	for key in items do
		table.insert(keys, key)
	end

	return keys
end

function Tablekit.Values(items)
	local result = {}

	for _, item in items do
		table.insert(result, item)
	end

	return result
end

function Tablekit.MergeArrays(p, list)
	local clone = table.clone(p)
	table.move(list, 1, #list, #clone + 1, clone)
	return clone
end

function Tablekit.Reconcile(item, items)
	local clone = table.clone(item)

	for k, item2 in items do
		if clone[k] == nil then
			if typeof(item2) == "table" then
				clone[k] = Tablekit.DeepCopy(item2)
			else
				clone[k] = item2
			end
		elseif typeof(items[k]) == "table" then
			if typeof(item2) == "table" then
				clone[k] = Tablekit.Reconcile(item2, items[k])
			else
				clone[k] = Tablekit.DeepCopy(items[k])
			end
		end
	end

	return clone
end

function Tablekit.IsArray(list): boolean
	local count = 0
	for _ in list do
		count += 1
	end
	return count == #list
end

function Tablekit.IsDictionary(list): boolean
	local count = 0
	for _ in list do
		count += 1
	end
	return count ~= #list
end

function Tablekit.ToString(items): string
	local texts = {}

	for k, item in items do
		local text = if typeof(k) == "string" then `"{tostring(k)}"` else tostring(k)

		local text2 = tostring(item)
		local text3 = if typeof(item) == "string" then `"{text2}"` else text2

		local text4 = `\t[{text}] = {text3}`
		table.insert(texts, text4)
	end
	return "{\n" .. table.concat(texts, "\n") .. "\n}"
end

function Tablekit.ToArrayString(items): string
	local texts = {}

	for _, item in items do
		local text = tostring(item)
		local text2 = if typeof(item) == "string" then `"{text}"` else text

		table.insert(texts, text2)
	end
	return "{" .. table.concat(texts, ", ") .. "}"
end

function Tablekit.From(value)
	local typeName = typeof(value)
	if typeName == "string" then
		return string.split(value, "")
	elseif typeName == "Color3" then
		return { value.R, value.G, value.B }
	elseif typeName == "Vector2" then
		return { value.X, value.Y }
	elseif typeName == "Vector3" then
		return { value.X, value.Y, value.Z }
	elseif typeName == "NumberSequence" then
		return value.Keypoints
	elseif typeName == "Vector3int16" then
		return { value.X, value.Y, value.Z }
	elseif typeName == "Vector2int16" then
		return { value.X, value.Y }
	end
	return { value }
end

function Tablekit.Filter(items, callback)
	local result = {}

	for _, item in items do
		if callback(item) then
			table.insert(result, item)
		end
	end

	return result
end

function Tablekit.Some(tbl, callback): boolean
	for _, item in tbl do
		if callback(item) == true then
			return true
		end
	end
	return false
end

function Tablekit.IsFlat(items): boolean
	for _, item in items do
		if typeof(item) == "table" then
			return false
		end
	end
	return true
end

function Tablekit.Every(items, callback)
	for k, item in items do
		if not callback(item) then
			return false, k
		end
	end
	return true
end

function Tablekit.HasKey(dict, key): boolean
	return dict[key] ~= nil
end

function Tablekit.HasValue(items, value): boolean
	for _, item in items do
		if item == value then
			return true
		end
	end
	return false
end

function Tablekit.IsEmpty(items): boolean
	return next(items) == nil
end

return table.freeze(Tablekit)