local fusion = require("./types/fusion")

local function connect(value, callback)
	if typeof(value) == "RBXScriptSignal" then
		local connection
		connection = value:Connect(function(...)
			if connection.Connected then
				callback(...)
			end
		end)

		return connection
	end

	assert(typeof(value) == "table", "[pretty-fusion-utils] Event-like should be an object")
	if typeof(value.Connect) == "function" then
		return value:Connect(callback)
	elseif typeof(value.connect) == "function" then
		return value:connect(callback)
	elseif typeof(value.subscribe) == "function" then
		return value:subscribe(callback)
	end

	error("[pretty-fusion-utils] Event-like has no supported connect method")
end

local function bindDisconnect(value)
	if typeof(value) == "function" then
		return value
	elseif typeof(value) == "RBXScriptConnection" then
		return function()
			if value.Connected then
				value:Disconnect()
			end
		end
	end

	assert(typeof(value) == "table", "[pretty-fusion-utils] Connection-like should be an object")
	local disconnect = value.Disconnect or value.disconnect
	return function()
		disconnect(value)
	end
end

local function useEventListener(list, value, callback)
	local result = bindDisconnect(connect(value, callback))
	table.insert(list, result)
	return result
end

return useEventListener