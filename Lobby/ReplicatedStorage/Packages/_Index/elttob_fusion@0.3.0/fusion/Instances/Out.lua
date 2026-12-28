-- 3 of 3 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local checkLifetime = require(Package.Memory.checkLifetime)

local castToState = require(Package.State.castToState)

local keyCache = {}

local function Out(propertyName: string)
	local key = keyCache[propertyName]
	if key == nil then
		key = {
			type = "SpecialKey",
			kind = "Out",
			stage = "observer",
			apply = function(self, scope, value, applyTo)
				local ok, event = pcall(applyTo.GetPropertyChangedSignal, applyTo, propertyName)
				if not ok then
					External.logError("invalidOutProperty", nil, applyTo.ClassName, propertyName)
				end

				if not castToState(value) then
					External.logError("invalidOutType")
				end

				if value.kind ~= "Value" then
					External.logError("invalidOutType")
				end

				checkLifetime.bOutlivesA(
					scope,
					applyTo,
					value.scope,
					value.oldestTask,
					checkLifetime.formatters.propertyOutputsTo,
					propertyName
				)

				value:set(applyTo[propertyName])
				table.insert(
					scope,
					event:Connect(function()
						value:set(applyTo[propertyName])
					end)
				)
			end,
		}
		keyCache[propertyName] = key
	end
	return key
end

return Out