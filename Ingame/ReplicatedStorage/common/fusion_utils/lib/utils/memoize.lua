local function getCached(p, args) -- 1 equivalent call inferred from this helper
	local v = p
	for i = 1, args.n do
		v = v.children and v.children[args[i]]
		if not v then
			return nil
		end
	end
	return v.returns
end

local function setCached(p, args, returns)
	local v = p

	for i = 1, args.n do
		local arg = args[i]
		v.children = v.children or {}
		v.children[arg] = v.children[arg] or {}
		v = v.children[arg]
	end
	v.returns = returns
end

local function memoize(callback)
	local v = {}

	return function(...)
		local args = table.pack(...)

		local list = getCached(v, args) -- inferred equivalent call
		if not list then
			list = table.pack(callback(...))
			setCached(v, args, assert(list, "Luau"))
		end

		return table.unpack(list)
	end
end

return memoize