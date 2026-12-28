-- 3 of 3 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local checkLifetime = require(Package.Memory.checkLifetime)

local castToState = require(Package.State.castToState)

local keyCache = {}

local function AttributeOut(attributeName: string)
	local key = keyCache[attributeName]
	if key == nil then
		key = {
			type = "SpecialKey",
			kind = "AttributeOut",
			stage = "observer",
			apply = function(self, scope, value, applyTo)
				local event = applyTo:GetAttributeChangedSignal(attributeName)

				if not castToState(value) then
					External.logError("invalidAttributeOutType")
				end

				if value.kind ~= "Value" then
					External.logError("invalidAttributeOutType")
				end

				checkLifetime.bOutlivesA(
					scope,
					applyTo,
					value.scope,
					value.oldestTask,
					checkLifetime.formatters.attributeOutputsTo,
					attributeName
				)

				value:set(applyTo:GetAttribute(attributeName))
				table.insert(scope, event:Connect(function()
					value:set(applyTo:GetAttribute(attributeName))
				end))
			end,
		}
		keyCache[attributeName] = key
	end
	return key
end

return AttributeOut