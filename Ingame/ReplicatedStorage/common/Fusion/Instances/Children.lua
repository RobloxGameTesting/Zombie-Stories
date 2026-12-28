local Package = script.Parent.Parent
local PubTypes = require(Package.PubTypes)
local logWarn = require(Package.Logging.logWarn)
local Observer = require(Package.State.Observer)
local xtypeof = require(Package.Utility.xtypeof)

local Children = {}
Children.type = "SpecialKey"
Children.kind = "Children"
Children.stage = "descendants"

function Children:apply(p, parent, list)
	local scopeSet = {}
	local byScope = {}

	local disconnectsByScope = {}
	local byScope2 = {}

	local flag = false
	local fn

	local function updateChildren()
		if not flag then
			return
		end
		flag = false

		byScope, scopeSet = scopeSet, byScope
		byScope2, disconnectsByScope = disconnectsByScope, byScope2
		table.clear(scopeSet)
		table.clear(disconnectsByScope)

		local function processChild(scope, p: string?)
			local result = xtypeof(scope)

			if result == "Instance" then
				scopeSet[scope] = true
				if byScope[scope] == nil then
					scope.Parent = parent
				else
					byScope[scope] = nil
				end

				return
			end

			if result == "State" then
				local result2 = scope:get(false)

				if result2 ~= nil then
					processChild(result2, p)
				end

				local disconnect = byScope2[scope]
				if disconnect == nil then
					disconnect = Observer(scope):onChange(fn)
				else
					byScope2[scope] = nil
				end

				disconnectsByScope[scope] = disconnect
			elseif result == "table" then
				for k, v in pairs(scope) do
					local typeName = typeof(k)
					local v2

					if typeName == "string" then
						v2 = k
					elseif typeName == "number" and p ~= nil then
						v2 = p .. "_" .. k
					end

					processChild(v, v2)
				end
			else
				logWarn("unrecognisedChildType", result)
			end
		end

		if p ~= nil then
			processChild(p)
		end

		for k in pairs(byScope) do
			k.Parent = nil
		end

		for _, fn2 in pairs(byScope2) do
			fn2()
		end
	end

	fn = function()
		if not flag then
			flag = true
			task.defer(updateChildren)
		end
	end

	table.insert(list, function()
		p = nil
		flag = true
		updateChildren()
	end)

	flag = true
	updateChildren()
end

return Children