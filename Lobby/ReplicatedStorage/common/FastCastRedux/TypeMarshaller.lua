local typeof2 = typeof
local function typeof(value)
	local typeName = typeof2(value)
	if typeName ~= "table" then return typeName end

	local metatable = getmetatable(value)
	if typeof2(metatable) ~= "table" then return typeName end

	local __type = metatable.__type
	if __type == nil then return typeName end

	return __type
end

return typeof