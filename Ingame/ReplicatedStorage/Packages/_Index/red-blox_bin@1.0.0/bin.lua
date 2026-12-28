local Spawn = require(script.Parent.Spawn)

return function()
	local connections = {}

	return function(connection)
		table.insert(connections, connection)

		return connection
	end, function()
		for _, connection in connections do
			if typeof(connection) == "Instance" then
				connection:Destroy()
			elseif typeof(connection) == "RBXScriptConnection" then
				connection:Disconnect()
			elseif typeof(connection) == "function" then
				Spawn(connection)
			end
		end

		table.clear(connections)
	end
end