local Dialogue = {}
local valuesByKey = {}

local function register(moduleScript)
	if not moduleScript:IsA("ModuleScript") then
		return
	end
	local success, result = pcall(require, moduleScript)
	if not success then
		warn(string.format("[LobbyDialogue] Failed to require %s: %s", moduleScript:GetFullName(), tostring(result)))
		return
	end
	if type(result) ~= "table" or type(result.id) ~= "string" then
		warn(string.format("[LobbyDialogue] %s did not return a dialogue tree with an id", moduleScript:GetFullName()))
		return
	end
	valuesByKey[result.id] = result
end

for _, child in ipairs(script:GetChildren()) do
	register(child)
end

function Dialogue.Get(key)
	return valuesByKey[key]
end

function Dialogue.GetIds()
	local ids = {}
	for id in pairs(valuesByKey) do
		table.insert(ids, id)
	end
	table.sort(ids)
	return ids
end

return Dialogue