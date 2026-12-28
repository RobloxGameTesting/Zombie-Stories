local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.common:FindFirstChild("Fusion", true))
local Value, Computed = Fusion.Value, Fusion.Computed

local v = {
	textSize = 0.02,
	headerSize = 0.025,
	subSize = 0.014,
	cornerSize = 0.0049,
}

local modulesByName = {}
local options = {}
for _, moduleScript in ipairs(script:GetChildren()) do
	if moduleScript:IsA("ModuleScript") then
		modulesByName[moduleScript.Name] = require(moduleScript)
		table.insert(options, moduleScript.Name)
	end
end

local dict = { Nord = 1, Dark = 2, Light = 3, Ocean = 4, Autumn = 5, Demon = 6 }

table.sort(options, function(a, b)
	return (dict[a] or 100) < (dict[b] or 100)
end)

local Theme = { options = options }

function Theme.init(name)
	Theme.name = name

	local value = Value(workspace.CurrentCamera.ViewportSize.Y)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		value:set(workspace.CurrentCamera.ViewportSize.Y)
	end)

	for k in pairs(modulesByName.Nord) do
		Theme[k] = Computed(function()
			local nameValue = name:get()
			local entry = (modulesByName[nameValue] or modulesByName.Nord)[k]
			return entry:get()
		end)
	end

	for k, v2 in pairs(v) do
		Theme[k] = Computed(function()
			return math.floor(value:get() * v2)
		end)
	end
end

return Theme