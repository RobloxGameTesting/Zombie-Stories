local function deepCopy(items)
	local result = {}
	for k, item in pairs(items) do
		if type(item) == "table" then
			result[k] = deepCopy(item)
		else
			result[k] = item
		end
	end
	return result
end

return deepCopy