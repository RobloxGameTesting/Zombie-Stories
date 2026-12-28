-- 1 of 1 functions is the same as in roact 1.4.0 (Roblox/roact, Apache-2.0) and takes its names from there

local Symbol = {}

function Symbol.named(name)
	assert(type(name) == "string", "Symbols must be created using a string name!")

	local self = newproxy(true)

	local wrappedName = ("Symbol(%s)"):format(name)

	getmetatable(self).__tostring = function(): string
		return wrappedName
	end

	return self
end

return Symbol