local IconRegistry = {}
IconRegistry.__index = IconRegistry
function IconRegistry.new(options)
	local self = setmetatable({ _definitions = {} }, IconRegistry)
	for k, option in pairs(options or {}) do
		self:Register(k, option)
	end
	return self
end
function IconRegistry:Register(value, option)
	assert(type(value) == "string" and value ~= "", "Expected icon name")
	assert(type(option) == "table" and type(option.Label) == "string", "Icons need readable Label")
	local clone = table.clone(option)
	clone.AspectRatio = clone.AspectRatio or 1
	assert(clone.AspectRatio > 0 and clone.AspectRatio < math.huge, "Invalid aspect ratio")
	self._definitions[value] = table.freeze(clone)
end
function IconRegistry:Resolve(key)
	return self._definitions[key] or { Label = "[" .. key .. "]" }
end
return IconRegistry