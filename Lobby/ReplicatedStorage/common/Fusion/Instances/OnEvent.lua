local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local logError = require(Package.Logging.logError)

local function getProperty_unsafe(instance, key: string)
	return instance[key]
end

local function OnEvent(p: string)
	local v = {}
	v.type = "SpecialKey"
	v.kind = "OnEvent"
	v.stage = "observer"

	function v:apply(callback, instance, list)
		local success, result = pcall(getProperty_unsafe, instance, p)
		if not success or typeof(result) ~= "RBXScriptSignal" then
			logError("cannotConnectEvent", nil, instance.ClassName, p)
		elseif typeof(callback) ~= "function" then
			logError("invalidEventHandler", nil, p)
		else
			table.insert(list, result:Connect(callback))
		end
	end

	return v
end

return OnEvent