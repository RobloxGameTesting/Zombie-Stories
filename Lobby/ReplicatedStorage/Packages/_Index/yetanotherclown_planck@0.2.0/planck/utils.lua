local function getSystem(value)
	if type(value) == "function" then
		return value
	elseif type(value) == "table" and value.system then
		return value.system
	end
	return nil
end

local function getSystemName(value)
	local systemName = debug.info(value, "n")
	if not systemName or string.len(systemName) == 0 then
		local info, line = debug.info(value, "sl")
		systemName = `{info}:{line}`
	end

	return systemName
end

local function isPhase(p)
	if type(p) == "table" and p._type == "phase" then
		return p
	end
	return nil
end

local function isPipeline(p)
	if type(p) == "table" and p._type == "pipeline" then
		return p
	end
	return nil
end

local function getEventIdentifier(p, p2): string
	return `{p}{p2 and `@{p2}` or ""}`
end

local keys = { "Connect", "On", "on", "connect" }

local keys2 = { "disconnect", "Disconnect", "destroy", "Destroy" }

local function disconnectEvent(value)
	if type(value) == "function" then
		value()
	elseif typeof(value) == "RBXScriptConnection" then
		value:Disconnect()
	elseif type(value) == "table" then
		for _, key in keys2 do
			if value[key] and type(value[key]) == "function" then
				value[key](value)
				return
			end
		end
	end
end

local function getConnectFunction(dict, value)
	local v = dict

	if typeof(value) == "RBXScriptSignal" or type(value) == "table" then
		v = value
	elseif type(value) == "string" then
		v = dict[value]
	end

	if type(v) == "function" then
		return v
	elseif typeof(v) == "RBXScriptSignal" then
		return function(p)
			return v:Connect(p)
		end
	end

	if type(v) == "table" then
		if type(value) == "function" then
			return function(p)
				return value(v, p)
			end
		end

		for _, key in keys do
			if type(v[key]) == "function" then
				return function(p)
					return v[key](v, p)
				end
			end
		end
	end

	return nil
end

local function isValidEvent(p, value): boolean
	return getConnectFunction(p, value) ~= nil
end

return {
	getSystem = getSystem,
	getSystemName = getSystemName,
	isPhase = isPhase,
	isPipeline = isPipeline,
	getEventIdentifier = getEventIdentifier,
	isValidEvent = isValidEvent,
	getConnectFunction = getConnectFunction,
	disconnectEvent = disconnectEvent,
}