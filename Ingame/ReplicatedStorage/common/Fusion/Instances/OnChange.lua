local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local logError = require(Package.Logging.logError)

local function OnChange(key: string)
	local v = {}
	v.type = "SpecialKey"
	v.kind = "OnChange"
	v.stage = "observer"

	function v:apply(callback, instance, list)
		local success, propertyChangedSignal = pcall(instance.GetPropertyChangedSignal, instance, key)
		if not success then
			logError("cannotConnectChange", nil, instance.ClassName, key)
		elseif typeof(callback) ~= "function" then
			logError("invalidChangeHandler", nil, key)
		else
			table.insert(list, propertyChangedSignal:Connect(function()
				callback(instance[key])
			end))
		end
	end

	return v
end

return OnChange