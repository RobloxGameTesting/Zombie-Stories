-- 4 of 4 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)
local Observer = require(Package.Graph.Observer)
local peek = require(Package.State.peek)
local castToState = require(Package.State.castToState)
local doCleanup = require(Package.Memory.doCleanup)

return {
	type = "SpecialKey",
	kind = "Children",
	stage = "descendants",
	apply = function(self, scope, value, applyTo)
		local newParented = {}
		local oldParented = {}

		local newScopes = {}
		local oldScopes = {}

		local function updateChildren()
			oldParented, newParented = newParented, oldParented
			oldScopes, newScopes = newScopes, oldScopes

			local function processChild(child, autoName: string?)
				local childType = typeof(child)

				if childType == "Instance" then
					newParented[child] = true
					if oldParented[child] == nil then
						child.Parent = applyTo
					else
						oldParented[child] = nil
					end

					return
				end

				if castToState(child) then
					local value = peek(child)

					if value ~= nil then
						processChild(value, autoName)
					end

					local childScope = oldScopes[child]
					if childScope == nil then
						childScope = {}
						Observer(childScope, child):onChange(updateChildren)
					else
						oldScopes[child] = nil
					end

					newScopes[child] = childScope
				elseif childType == "table" then
					for key, subChild in pairs(child) do
						local keyType = typeof(key)
						local subAutoName

						if keyType == "string" then
							subAutoName = key
						elseif keyType == "number" and autoName ~= nil then
							subAutoName = autoName .. "_" .. key
						end

						processChild(subChild, subAutoName)
					end
				else
					External.logWarn("unrecognisedChildType", childType)
				end
			end

			if value ~= nil then
				processChild(value)
			end

			for oldInstance in pairs(oldParented) do
				oldInstance.Parent = nil
			end
			table.clear(oldParented)

			for oldState, childScope in pairs(oldScopes) do
				doCleanup(childScope)
			end
			table.clear(oldScopes)
		end

		table.insert(scope, function()
			value = nil
			updateChildren()
		end)

		updateChildren()
	end,
}