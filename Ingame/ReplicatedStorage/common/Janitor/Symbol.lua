local function Symbol(p: string)
	local proxy = newproxy(true)
	local metatable = getmetatable(proxy)
	function metatable.__tostring(): string
		return p
	end

	return proxy
end

return Symbol