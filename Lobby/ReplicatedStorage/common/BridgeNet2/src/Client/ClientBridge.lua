local ClientConnection = require("./ClientConnection")
local ClientIdentifiers = require("./ClientIdentifiers")
local ClientProcess = require("./ClientProcess")
local Constants = require("../Constants")
local Output = require("../Utilities/Output")
local TableKit = require("../../TableKit")
local RemotePacketSizeCounter = require("../../RemotePacketSizeCounter")
local Types = require("../Types")
local Promise = require("../../../Promise")

local count = 0

local function toStringData(p) -- 4 equivalent calls inferred from this helper
	if typeof(p) == "table" then
		return TableKit.ToString(p)
	end
	return tostring(p)
end

local class = {}

local class2 = { __index = class }

function class2:__tostring(): string
	return "ClientBridge"
end

function class:RateLimit()
	Output.warn("cannot call :RateLimit() from client")
end

function class:DisableRateLimit()
	Output.warn("cannot call :DisableRateLimit() from client")
end

function class:InboundMiddleware(inboundMiddleware)
	Output.fatalAssert(tostring(self) == "ClientBridge", "InboundMiddleware called with . instead of :")
	Output.fatalAssert(
		typeof(inboundMiddleware) == "table",
		string.format("InboundMiddleware takes table, got %*", typeof(inboundMiddleware))
	)
	Output.warnAssert(TableKit.IsArray(inboundMiddleware), "InboundMiddleware takes array, got dictionary.")

	self._inboundMiddleware = inboundMiddleware
end

function class:OutboundMiddleware(outboundMiddleware)
	Output.fatalAssert(tostring(self) == "ClientBridge", "OutboundMiddleware called with . instead of :")
	Output.fatalAssert(
		typeof(outboundMiddleware) == "table",
		string.format("OutboundMiddleware takes table, got %*", typeof(outboundMiddleware))
	)
	Output.warnAssert(TableKit.IsArray(outboundMiddleware), "InboundMiddleware takes array, got dictionary.")

	self._outboundMiddleware = outboundMiddleware
end

function class:Fire(p)
	Output.fatalAssert(tostring(self) == "ClientBridge", "Fire called with . instead of :")

	if self._outboundMiddleware ~= nil then
		local v = p

		for _, fn in self._outboundMiddleware do
			local result = fn(v)
			if typeof(result) ~= "table" then
				Output.silent(
					string.format(
						"Inbound middleware on bridge %* did not return a table; ignoring the return.",
						self._name
					)
				)
			else
				v = result
			end
		end

		if self.Logging then
			local text = string.format(
				Constants.CLIENT_FIRE_LOG,
				self._name,
				toStringData(v), -- inferred equivalent call
				RemotePacketSizeCounter.GetDataByteSize(v)
			)
			Output.log(text)
		end

		ClientProcess.addToQueue(self._identifier, v)
	else
		if self.Logging then
			local text = string.format(
				Constants.CLIENT_FIRE_LOG,
				self._name,
				toStringData(p), -- inferred equivalent call
				RemotePacketSizeCounter.GetDataByteSize(p)
			)
			Output.log(text)
		end

		ClientProcess.addToQueue(self._identifier, p)
	end
end

function class:Connect(callback)
	Output.fatalAssert(tostring(self) == "ClientBridge", "connect called with . instead of :")
	Output.typecheck("function", "Connect", "callback", callback)

	return ClientConnection(self._identifier, function(list)
		if typeof(list) == "table" and list[1] == ClientIdentifiers.ref("REQUEST") then
			return
		elseif self._inboundMiddleware ~= nil then
			local v = list

			for _, fn in self._inboundMiddleware do
				local result = fn(v)
				if typeof(result) ~= "table" then
					Output.silent(
						string.format(
							"Inbound middleware on bridge %* did not return a table; ignoring the return.",
							self._name
						)
					)
				else
					v = result
				end
			end

			if self.Logging then
				local text = string.format(
					Constants.CLIENT_CONNECT_LOG,
					self._name,
					toStringData(v), -- inferred equivalent call
					RemotePacketSizeCounter.GetDataByteSize(v)
				)
				Output.log(text)
			end

			callback(v)
		else
			if self.Logging then
				local text = string.format(
					Constants.CLIENT_CONNECT_LOG,
					self._name,
					toStringData(list), -- inferred equivalent call
					RemotePacketSizeCounter.GetDataByteSize(list)
				)
				Output.log(text)
			end

			callback(list)
		end
	end)
end

function class:Wait()
	Output.fatalAssert(tostring(self) == "ClientBridge", "Wait called with . instead of :")

	local thread = coroutine.running()
	self:Once(function(p)
		coroutine.resume(thread, p)
	end)
	return coroutine.yield()
end

function class:Invoke(p)
	local promise = Promise.new(function(resolve, _)
		local result = self:InvokeServerAsync(p)

		resolve(result)
	end)

	return promise
end

function class:InvokeServerAsync(player)
	Output.fatalAssert(tostring(self) == "ClientBridge", "InvokeServerAsync called with . instead of :")
	local v = count
	count += 1
	self:Fire({ ClientIdentifiers.ref("REQUEST"), v, player })
	local thread = coroutine.running()
	local fn
	fn = ClientProcess.connect(self._identifier, function(list)
		if typeof(list) ~= "table" then
			return
		end
		if list[1] == ClientIdentifiers.ref("REQUEST") and list[2] == v then
			fn()
			coroutine.resume(thread, list[3])
		end
	end)
	return coroutine.yield()
end

function class:Once(callback)
	Output.fatalAssert(tostring(self) == "ClientBridge", "Once called with . instead of :")

	local connection
	connection = self:Connect(function(p)
		connection:Disconnect()
		callback(p)
	end)

	return connection
end

function class.Destroy(p)
	Output.fatalAssert(tostring(p) == "ClientBridge", "Destroy called with . instead of :")

	table.clear(p)
	setmetatable(p, nil)
end

return function(name: string)
	local self = setmetatable({
		Logging = false,

		_identifier = ClientIdentifiers.ref(name),
		_name = name,
		_inboundMiddleware = {},
		_outboundMiddleware = {},
	}, class2)

	ClientProcess.registerBridge(self._identifier)

	return self
end