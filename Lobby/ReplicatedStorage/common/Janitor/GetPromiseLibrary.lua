local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local list = { script.Parent.Parent, ReplicatedFirst, ReplicatedStorage, ServerScriptService, ServerStorage }

local function FindFirstDescendantWithNameAndClassName(object, p: string, p2: string)
	local descendants = object:QueryDescendants(p2 .. "#" .. p)
	if #descendants > 0 then
		return descendants[1]
	end
	return nil
end

local function GetPromiseLibrary()
	local Plugin = script:FindFirstAncestorOfClass("Plugin")
	local v

	if Plugin then
		local descendants = Plugin:QueryDescendants("ModuleScript#Promise")
		local moduleScript = if #descendants > 0 then descendants[1] else nil

		if moduleScript then
			return true, require(moduleScript)
		end
	else
		local moduleScript
		for _, item in ipairs(list) do
			local descendants = item:QueryDescendants("ModuleScript#Promise")
			moduleScript = if #descendants > 0 then descendants[1] else nil

			if moduleScript then
				break
			end
		end

		if moduleScript then
			return true, require(moduleScript)
		end
	end
	v = false
	return v
end

return GetPromiseLibrary