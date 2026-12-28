local loaded = require(script.Parent.loader).load(script)

local Signal = loaded("Signal")
local BaseObject = loaded("BaseObject")

local ServiceBag = setmetatable({}, BaseObject)
ServiceBag.ClassName = "ServiceBag"
ServiceBag.__index = ServiceBag

function ServiceBag.new(parentProvider)
	local self = setmetatable(BaseObject.new(), ServiceBag)

	self._services = {}
	self._parentProvider = parentProvider

	self._serviceTypesToInitializeSet = {}
	self._initializedServiceTypeSet = {}
	self._initializing = false

	self._serviceTypesToStart = {}

	self._destroying = Signal.new()
	self._maid:GiveTask(self._destroying)

	return self
end

function ServiceBag.isServiceBag(instance): boolean
	return type(instance) == "table" and instance.ClassName == "ServiceBag"
end

function ServiceBag:GetService(value)
	if typeof(value) == "Instance" then
		value = loaded(value)
	end

	assert(type(value) == "table", "Bad serviceType definition")

	local service = self._services[value]
	if service then
		self:_ensureInitialization(value)
		return self._services[value]
	end
	if self._parentProvider then
		return self._parentProvider:GetService(value)
	end

	self:_addServiceType(value)
	self:_ensureInitialization(value)
	return self._services[value]
end

function ServiceBag:HasService(instance): boolean
	if typeof(instance) == "Instance" then
		instance = loaded(instance)
	end

	if self._services[instance] then
		return true
	end
	return false
end

function ServiceBag:Init()
	assert(not self._initializing, "Already initializing")
	assert(self._serviceTypesToInitializeSet, "Already initialized")
	self._initializing = true

	while next(self._serviceTypesToInitializeSet) do
		local key = next(self._serviceTypesToInitializeSet)
		self._serviceTypesToInitializeSet[key] = nil

		self:_ensureInitialization(key)
	end

	self._serviceTypesToInitializeSet = nil
	self._initializing = false
end

function ServiceBag:Start()
	assert(self._serviceTypesToStart, "Already started")
	assert(not self._initializing, "Still initializing")

	while next(self._serviceTypesToStart) do
		local key = table.remove(self._serviceTypesToStart)
		local service = assert(self._services[key], "No service")

		if service.Start then
			local thread
			task.spawn(function()
				thread = coroutine.running()
				service:Start()
			end)

			assert(coroutine.status(thread) == "dead", "Starting service yielded")
		end
	end

	self._serviceTypesToStart = nil
end

function ServiceBag:IsStarted(): boolean
	return self._serviceTypesToStart == nil
end

function ServiceBag:CreateScope()
	local serviceBag = ServiceBag.new(self)

	self:_addServiceType(serviceBag)

	self._maid[serviceBag] = serviceBag._destroying:Connect(function()
		self._maid[serviceBag] = nil
		self._services[serviceBag] = nil
	end)

	return serviceBag
end

function ServiceBag:_addServiceType(key)
	if not self._serviceTypesToInitializeSet then
		error(("Already finished initializing, cannot add %q"):format(tostring(key)))
		return
	end

	if self._services[key] then
		return
	end

	local object = setmetatable({}, { __index = key })
	self._services[key] = object

	self:_ensureInitialization(key)
end

function ServiceBag:_ensureInitialization(key)
	if self._initializedServiceTypeSet[key] then
		return
	end

	if self._initializing then
		self._serviceTypesToInitializeSet[key] = nil
		self._initializedServiceTypeSet[key] = true
		self:_initService(key)
	elseif self._serviceTypesToInitializeSet then
		self._serviceTypesToInitializeSet[key] = true
	else
		error("[ServiceBag._ensureInitialization] - Cannot initialize past initializing phase ")
	end
end

function ServiceBag:_initService(key)
	local service = assert(self._services[key], "No service")

	if service.Init then
		local thread
		task.spawn(function()
			thread = coroutine.running()
			service:Init(self)
		end)

		assert(coroutine.status(thread) == "dead", "Initializing service yielded")
	end

	table.insert(self._serviceTypesToStart, key)
end

function ServiceBag:Destroy()
	local metatable = getmetatable(ServiceBag)

	self._destroying:Fire()

	local services = self._services
	local key, value = next(services)
	while value ~= nil do
		services[key] = nil
		if value.Destroy then
			value:Destroy()
		end
		key, value = next(services)
	end

	metatable.Destroy(self)
end

return ServiceBag