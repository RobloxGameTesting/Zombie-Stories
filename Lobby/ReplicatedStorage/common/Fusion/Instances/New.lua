local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local defaultProps = require(Package.Instances.defaultProps)
local applyInstanceProps = require(Package.Instances.applyInstanceProps)
local logError = require(Package.Logging.logError)

local function New(key: string)
	return function(p)
		local success, result = pcall(Instance.new, key)

		if not success then
			logError("cannotCreateClass", nil, key)
		end

		local defaultProp = defaultProps[key]
		if defaultProp ~= nil then
			for k, v in pairs(defaultProp) do
				result[k] = v
			end
		end

		applyInstanceProps(p, result)

		return result
	end
end

return New