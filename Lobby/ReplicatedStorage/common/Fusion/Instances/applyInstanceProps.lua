local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local cleanup = require(Package.Utility.cleanup)
local xtypeof = require(Package.Utility.xtypeof)
local logError = require(Package.Logging.logError)
local Observer = require(Package.State.Observer)

local function setProperty_unsafe(instance, key: string, value)
	instance[key] = value
end

local function testPropertyAssignable(instance, key: string)
	instance[key] = instance[key]
end

local function setProperty(instance, key: string, value)
	if not pcall(setProperty_unsafe, instance, key, value) then
		if pcall(testPropertyAssignable, instance, key) then
			local typeName = typeof(value)
			local typeName2 = typeof(instance[key])
			logError("invalidPropertyType", nil, instance.ClassName, key, typeName2, typeName)
		elseif instance == nil then
			logError("setPropertyNilRef", nil, key, tostring(value))
		else
			logError("cannotAssignProperty", nil, instance.ClassName, key)
		end
	end
end

local function bindProperty(instance, p: string, object, list)
	if xtypeof(object) == "State" then
		local flag = false
		local function updateLater()
			if not flag then
				flag = true
				task.defer(function()
					flag = false
					setProperty(instance, p, object:get(false))
				end)
			end
		end

		setProperty(instance, p, object:get(false))
		table.insert(list, Observer(object):onChange(updateLater))
		return
	end

	setProperty(instance, p, object)
end

local function applyInstanceProps(props, instance)
	local v = {
		self = {},
		descendants = {},
		ancestor = {},
		observer = {},
	}
	local list = {}

	for k, object in pairs(props) do
		local result = xtypeof(k)

		if result == "string" then
			if k ~= "Parent" then
				bindProperty(instance, k, object, list)
			end
		elseif result == "SpecialKey" then
			local stage = k.stage
			local entry = v[stage]
			if entry == nil then
				logError("unrecognisedPropertyStage", nil, stage)
			else
				entry[k] = object
			end
		else
			logError("unrecognisedPropertyKey", nil, xtypeof(k))
		end
	end

	for k, value in pairs(v.self) do
		k:apply(value, instance, list)
	end
	for k, descendant in pairs(v.descendants) do
		k:apply(descendant, instance, list)
	end

	if props.Parent ~= nil then
		bindProperty(instance, "Parent", props.Parent, list)
	end

	for k, v2 in pairs(v.ancestor) do
		k:apply(v2, instance, list)
	end
	for k, v2 in pairs(v.observer) do
		k:apply(v2, instance, list)
	end

	instance.Destroying:Connect(function()
		cleanup(list)
	end)
end

return applyInstanceProps