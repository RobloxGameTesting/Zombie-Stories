-- 3 of 3 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)

local checkLifetime = require(Package.Memory.checkLifetime)

local Observer = require(Package.Graph.Observer)

local castToState = require(Package.State.castToState)
local peek = require(Package.State.peek)

local keyCache = {}

local function Attribute(attributeName: string)
	local key = keyCache[attributeName]
	if key == nil then
		key = {
			type = "SpecialKey",
			kind = "Attribute",
			stage = "self",
			apply = function(self, scope, value, applyTo)
				if castToState(value) then
					checkLifetime.bOutlivesA(
						scope,
						applyTo,
						value.scope,
						value.oldestTask,
						checkLifetime.formatters.boundAttribute,
						attributeName
					)
					Observer(scope, value):onBind(function()
						applyTo:SetAttribute(attributeName, peek(value))
					end)
				else
					applyTo:SetAttribute(attributeName, value)
				end
			end,
		}
		keyCache[attributeName] = key
	end
	return key
end

return Attribute