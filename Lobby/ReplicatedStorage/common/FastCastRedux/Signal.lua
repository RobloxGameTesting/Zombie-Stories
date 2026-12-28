local TypeDefinitions = require("./TypeDefinitions")

local TestService = game:GetService("TestService")
local Table = require("./Table")

local Signal = {}
Signal.__index = Signal
Signal.__type = "Signal"
local class = {}
class.__index = class
class.__type = "SignalConnection"

function Signal.new(name: string)
	local self = {
		Name = name,
		Connections = {},
		YieldingThreads = {},
	}
	return setmetatable(self, Signal)
end

local function NewConnection(signal, delegate) -- 1 equivalent call inferred from this helper
	local self = {
		Signal = signal,
		Delegate = delegate,
		Index = -1,
	}
	return setmetatable(self, class)
end

local function ThreadAndReportError(delegate, list, name: string)
	local thread = coroutine.create(function()
		delegate(unpack(list))
	end)
	local success, result = coroutine.resume(thread)
	if not success then
		TestService:Error(string.format("Exception thrown in your %s event handler: %s", name, result))
		TestService:Checkpoint(debug.traceback(thread))
	end
end

function Signal:Connect(delegate)
	assert(
		getmetatable(self) == Signal,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Connect",
			"Signal.new()"
		)
	)
	local connection = NewConnection(self, delegate) -- inferred equivalent call
	connection.Index = #self.Connections + 1
	Table.insert(self.Connections, connection.Index, connection)
	return connection
end

function Signal:Fire(...)
	assert(
		getmetatable(self) == Signal,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Fire",
			"Signal.new()"
		)
	)
	local pack = Table.pack(...)
	local connections = self.Connections
	local yieldingThreads = self.YieldingThreads
	for i = 1, #connections do
		local connection = connections[i]
		if connection.Delegate ~= nil then
			ThreadAndReportError(connection.Delegate, pack, connection.Signal.Name)
		end
	end
	for i = 1, #yieldingThreads do
		local yieldingThread = yieldingThreads[i]
		if yieldingThread ~= nil then
			coroutine.resume(yieldingThread, ...)
		end
	end
end

function Signal:FireSync(...)
	assert(
		getmetatable(self) == Signal,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"FireSync",
			"Signal.new()"
		)
	)
	local list = Table.pack(...)
	local connections = self.Connections
	local yieldingThreads = self.YieldingThreads
	for i = 1, #connections do
		local connection = connections[i]
		if connection.Delegate ~= nil then
			connection.Delegate(unpack(list))
		end
	end
	for i = 1, #yieldingThreads do
		local yieldingThread = yieldingThreads[i]
		if yieldingThread ~= nil then
			coroutine.resume(yieldingThread, ...)
		end
	end
end

function Signal:Wait()
	assert(
		getmetatable(self) == Signal,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Wait",
			"Signal.new()"
		)
	)

	local thread = coroutine.running()
	Table.insert(self.YieldingThreads, thread)
	local list = { coroutine.yield() }
	Table.removeObject(self.YieldingThreads, thread)
	return unpack(list)
end

function Signal:Dispose()
	assert(
		getmetatable(self) == Signal,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Dispose",
			"Signal.new()"
		)
	)
	local connections = self.Connections
	for i = 1, #connections do
		connections[i]:Disconnect()
	end
	self.Connections = {}
	setmetatable(self, nil)
end

function class:Disconnect()
	assert(
		getmetatable(self) == class,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Disconnect",
			"private function NewConnection()"
		)
	)
	Table.remove(self.Signal.Connections, self.Index)
	self.SignalStatic = nil
	self.Delegate = nil
	self.YieldingThreads = {}
	self.Index = -1
	setmetatable(self, nil)
end

return Signal