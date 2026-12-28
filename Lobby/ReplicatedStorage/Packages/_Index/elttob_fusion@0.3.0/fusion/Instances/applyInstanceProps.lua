-- 4 of 4 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local parseError = require(Package.Logging.parseError)

local checkLifetime = require(Package.Memory.checkLifetime)

local Observer = require(Package.Graph.Observer)

local castToState = require(Package.State.castToState)
local peek = require(Package.State.peek)

local xtypeof = require(Package.Utility.xtypeof)

local function setProperty_unsafe(instance, key: string, value)
	instance[key] = value
end

local function testPropertyAssignable(instance, key: string)
	instance[key] = instance[key]
end

local function setProperty(instance, property: string, value)
	local success, err = xpcall(setProperty_unsafe, parseError, instance, property, value)

	if not success then
		if pcall(testPropertyAssignable, instance, property) then
			local givenType = typeof(value)
			local expectedType = typeof(instance[property])

			if givenType == expectedType then
				External.logErrorNonFatal("propertySetError", err)
			else
				External.logErrorNonFatal(
					"invalidPropertyType", nil, instance.ClassName, property, expectedType, givenType
				)
			end
		else
			External.logErrorNonFatal("cannotAssignProperty", nil, instance.ClassName, property)
		end
	end
end

local function bindProperty(scope, instance, property: string, value)
	if castToState(value) then
		checkLifetime.bOutlivesA(
			scope,
			instance,
			value.scope,
			value.oldestTask,
			checkLifetime.formatters.boundProperty,
			property
		)

		Observer(scope, value):onBind(function()
			setProperty(instance, property, peek(value))
		end)
	else
		setProperty(instance, property, value)
	end
end

local function applyInstanceProps(scope, props, applyTo)
	local specialKeys = {
		self = {},
		descendants = {},
		ancestor = {},
		observer = {},
	}

	for key, value in pairs(props) do
		local keyType = xtypeof(key)

		if keyType == "string" then
			if key ~= "Parent" then
				bindProperty(scope, applyTo, key, value)
			end
		elseif keyType == "SpecialKey" then
			local stage = key.stage
			local keys = specialKeys[stage]
			if keys == nil then
				External.logError("unrecognisedPropertyStage", nil, stage)
			else
				keys[key] = value
			end
		else
			External.logError("unrecognisedPropertyKey", nil, keyType)
		end
	end

	for key, value in pairs(specialKeys.self) do
		key:apply(scope, value, applyTo)
	end
	for key, value in pairs(specialKeys.descendants) do
		key:apply(scope, value, applyTo)
	end

	if props.Parent ~= nil then
		bindProperty(scope, applyTo, "Parent", props.Parent)
	end

	for key, value in pairs(specialKeys.ancestor) do
		key:apply(scope, value, applyTo)
	end
	for key, value in pairs(specialKeys.observer) do
		key:apply(scope, value, applyTo)
	end
end

return applyInstanceProps