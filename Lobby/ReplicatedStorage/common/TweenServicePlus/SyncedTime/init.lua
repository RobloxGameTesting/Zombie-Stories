local RunService = game:GetService("RunService")

local MasterClock = {}
MasterClock.__index = MasterClock
MasterClock.ClassName = "MasterClock"

function MasterClock.new(remoteEvent, remoteFunction)
	local self = setmetatable({}, MasterClock)

	self._remoteEvent = remoteEvent or error("No remoteEvent")
	self._remoteFunction = remoteFunction or error("No remoteFunction")

	self._remoteFunction.OnServerInvoke = function(_, p)
		return self:_handleDelayRequest(p)
	end
	self._remoteEvent.OnServerEvent:Connect(function(player)
		self._remoteEvent:FireClient(player, self:GetTime())
	end)

	task.defer(function()
		while true do
			task.wait(3.5)
			self:Sync()
		end
	end)

	return self
end

function MasterClock:IsSynced(): boolean
	return true
end

function MasterClock:GetTime(): number
	return tick()
end

function MasterClock:Sync()
	local time = self:GetTime()

	self._remoteEvent:FireAllClients(time)
end

function MasterClock:_handleDelayRequest(p)
	local time = self:GetTime()
	return time - p
end

local SlaveClock = {}
SlaveClock.__index = SlaveClock
SlaveClock.ClassName = "SlaveClock"
SlaveClock._offset = -1

function SlaveClock.new(remoteEvent, remoteFunction)
	local self = setmetatable({}, SlaveClock)

	self._remoteEvent = remoteEvent or error("No remoteEvent")
	self._remoteFunction = remoteFunction or error("No remoteFunction")

	self._remoteEvent.OnClientEvent:Connect(function(p)
		self:_handleSyncEvent(p)
	end)

	self._remoteEvent:FireServer()

	return self
end

function SlaveClock:GetTime()
	if not self:IsSynced() then
		warn("[SlaveClock][GetTime] - Slave clock is not yet synced")
		return self:_getLocalTime()
	end

	return self:_getLocalTime() - self._offset
end

function SlaveClock:IsSynced(): boolean
	return self._offset ~= -1
end

function SlaveClock:_getLocalTime(): number
	return tick()
end

function SlaveClock:_handleSyncEvent(p)
	local localTime = self:_getLocalTime()
	local difference = localTime - p

	local localTime2 = self:_getLocalTime()
	local result = self:_sendDelayRequest(localTime2)

	local offset = (difference - result) / 2
	local pneWayDelay = (difference + result) / 2

	self._offset = offset
	self._pneWayDelay = pneWayDelay
end

function SlaveClock:_sendDelayRequest(localTime)
	return self._remoteFunction:InvokeServer(localTime)
end

local function buildClock()
	local timeSyncEvent = script:WaitForChild("TimeSyncEvent")
	local delayedRequestEvent = script:WaitForChild("DelayedRequestEvent")

	if RunService:IsClient() and RunService:IsServer() then
		local masterClock = MasterClock.new(timeSyncEvent, delayedRequestEvent)
		timeSyncEvent.OnClientEvent:Connect(function() end)
		return masterClock
	elseif RunService:IsClient() then
		return SlaveClock.new(timeSyncEvent, delayedRequestEvent)
	end
	return MasterClock.new(timeSyncEvent, delayedRequestEvent)
end

return buildClock()