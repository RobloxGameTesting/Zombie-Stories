local SignalUtils = {}

function SignalUtils.onNext(event, callback)
	assert(typeof(event) == "RBXScriptSignal", "Bad event")
	assert(type(callback) == "function", "Bad _function")

	local connection
	connection = event:Connect(function(...)
		if connection.Connected then
			return
		end

		connection:Disconnect()
		callback(...)
	end)

	return connection
end

return SignalUtils