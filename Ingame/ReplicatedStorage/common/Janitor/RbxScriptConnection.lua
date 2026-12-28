local RbxScriptConnection = {}
RbxScriptConnection.Connected = true
RbxScriptConnection.__index = RbxScriptConnection

function RbxScriptConnection:Disconnect()
	if self.Connected then
		self.Connected = false
		self.Connection:Disconnect()
	end
end

function RbxScriptConnection._new(connection)
	return setmetatable({ Connection = connection }, RbxScriptConnection)
end

function RbxScriptConnection:__tostring(): string
	return "RbxScriptConnection<" .. tostring(self.Connected) .. ">"
end

return RbxScriptConnection