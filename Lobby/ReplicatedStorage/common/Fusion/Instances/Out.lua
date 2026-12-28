local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local logError = require(Package.Logging.logError)
local xtypeof = require(Package.Utility.xtypeof)

local function Out(key: string)
	local v = {}
	v.type = "SpecialKey"
	v.kind = "Out"
	v.stage = "observer"

	function v:apply(object, instance, list)
		local success, propertyChangedSignal = pcall(instance.GetPropertyChangedSignal, instance, key)
		if not success then
			logError("invalidOutProperty", nil, instance.ClassName, key)
		elseif xtypeof(object) ~= "State" or object.kind ~= "Value" then
			logError("invalidOutType")
		else
			object:set(instance[key])
			table.insert(
				list,
				propertyChangedSignal:Connect(function()
					object:set(instance[key])
				end)
			)

			table.insert(list, function()
				object:set(nil)
			end)
		end
	end

	return v
end

return Out