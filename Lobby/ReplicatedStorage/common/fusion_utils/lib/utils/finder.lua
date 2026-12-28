local Finder = {}
Finder.libraries = {}

local v = {
	tension = "number",
	friction = "number",
}

Finder.libraries.ripple = {
	name = "ripple",
	exports = {
		createMotion = "function",
		immediate = "function",
		linear = "function",
		spring = "function",
		tween = "function",
		config = {
			spring = {
				default = v,
				gentle = v,
				wobbly = v,
				stiff = v,
				slow = v,
				molasses = v,
			},
			linear = {
				default = { speed = "number" },
			},
			tween = {
				default = {
					time = "number",
					style = "EnumItem",
					direction = "EnumItem",
					repeatCount = "number",
					reverses = "boolean",
					delayTime = "number",
				},
			},
		},
	},
}

local function compareTypes(value, module): boolean
	if typeof(value) == "string" then
		return value == typeof(module)
	end

	if typeof(module) ~= "table" then
		return false
	end

	for k, value2 in value do
		if not compareTypes(value2, module[k]) then
			return false
		end
	end

	return true
end

function Finder.find(value, p: string)
	local parent = script.Parent.Parent
	local name = value.name:lower()

	while parent do
		local moduleScript = parent:FindFirstChild(value) or parent:FindFirstChild(name)

		if moduleScript and moduleScript:IsA("ModuleScript") then
			local module = require(moduleScript)
			if compareTypes(value, module) then
				return module
			end
		end

		parent = parent.Parent
	end

	error(`[pretty-fusion-utils] Cannot find library {value.name} for {p}`)
end

return Finder