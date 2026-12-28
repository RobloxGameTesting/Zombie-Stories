local Constants = require("../Constants")
local RemotePacketSizeCounter = require("../../RemotePacketSizeCounter")
local ServerProcess = require("./ServerProcess")
local TableKit = require("../../TableKit")
local Types = require("../Types")
local Output = require("../Utilities/Output")
local PlayerContainers = require("./PlayerContainers")
local ServerConnection = require("./ServerConnection")
local ServerIdentifiers = require("./ServerIdentifiers")

local Players = game:GetService("Players")

local function toStringData(value)
	if typeof(value) == "table" then
		if TableKit.IsArray(value) then
			return TableKit.ToArrayString(value)
		end
		return TableKit.ToString(value)
	end

	local text = ""
	local text2 = ""
	if typeof(value) == "CFrame" then
		text = "CFrame("
		text2 = ")"
	elseif typeof(value) == "Vector3" then
		text = "Vector3("
		text2 = ")"
	end
	return `{text}{tostring(value)}{text2}`
end

local class = {}

local class2 = { __index = class }

function class2:__tostring(): string
	return "ServerBridge"
end

function class:InboundMiddleware(inboundMiddleware)
	Output.fatalAssert(tostring(self) == "ServerBridge", "InboundMiddleware called with . instead of :")
	self._inboundMiddleware = inboundMiddleware
end

function class:OutboundMiddleware(outboundMiddleware)
	Output.fatalAssert(tostring(self) == "ServerBridge", "OutboundMiddleware called with . instead of :")
	self._outboundMiddleware = outboundMiddleware
end

function class:Connect(callback)
	Output.fatalAssert(tostring(self) == "ServerBridge", "Connect called with . instead of :")
	Output.typecheck("function", "Connect", "callback", callback)

	return ServerConnection(self._identifier, function(p, list)
		if typeof(list) == "table" and list[1] == ServerIdentifiers.ref("REQUEST") then
			return
		end

		if self.RateLimitActive then
			if self._rateMap[p] ~= nil then
				local rate = self._rateMap[p]
				self._rateMap[p] = rate + 1
			else
				self._rateMap[p] = 1
			end

			task.delay(1, function()
				local rate = self._rateMap[p]
				self._rateMap[p] = math.min(0, rate - 1)
			end)

			if self._rateMap[p] >= self._maxRate and not self._overflowFunction(p) then
				return
			end
		end

		if self._inboundMiddleware ~= nil then
			local v = list

			for _, fn in self._inboundMiddleware do
				local result = fn(p, v)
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

			if self.Logging and self.Logging then
				local text = string.format(
					Constants.SERVER_CONNECT_LOG,
					self._name,
					p.Name,
					toStringData(list),
					RemotePacketSizeCounter.GetDataByteSize(list)
				)
				Output.log(text)
			end

			callback(p, v)
		else
			if self.Logging then
				local text = string.format(
					Constants.SERVER_CONNECT_LOG,
					self._name,
					p.Name,
					toStringData(list),
					RemotePacketSizeCounter.GetDataByteSize(list)
				)
				Output.log(text)
			end

			callback(p, list)
		end
	end)
end

function class:RateLimit(maxRate: number, overflowFunction)
	Output.fatalAssert(tostring(self) == "ServerBridge", "RateLimit called with . instead of :")
	self.RateLimitActive = true
	self._overflowFunction = overflowFunction
	self._maxRate = maxRate
end

function class:DisableRateLimit()
	Output.fatalAssert(tostring(self) == "ServerBridge", "DisableRateLimit called with . instead of :")
	self.RateLimitActive = false
end

function class:Wait()
	Output.fatalAssert(tostring(self) == "ServerBridge", "Wait called with . instead of :")
	local thread = coroutine.running()
	self:Connect(function(a, b)
		coroutine.resume(thread, a, b)
	end)
	return coroutine.yield()
end

function class:Once(callback)
	Output.fatalAssert(tostring(self) == "ServerBridge", "Once called with . instead of :")
	Output.typecheck("function", "Once", "callback", callback)

	local connection
	connection = self:Connect(function(a, b)
		connection:Disconnect()
		callback(a, b)
	end)
	return connection
end

function class:FireAllInRangeExcept(vector3: Vector3, p: number, value, list)
	local players = {}
	local set = {}

	for _, item in ipairs(list) do
		set[item] = true
	end

	for _, player in Players:GetPlayers() do
		if player:DistanceFromCharacter(vector3) <= p and not set[player] then
			table.insert(players, player)
		end
	end

	self:Fire(PlayerContainers.Players(players), value)

	return players
end

function class:FireAllInRange(vector3: Vector3, p: number, value)
	local players = {}
	for _, player in Players:GetPlayers() do
		if player:DistanceFromCharacter(vector3) <= p then
			table.insert(players, player)
		end
	end

	self:Fire(PlayerContainers.Players(players), value)

	return players
end

function class:Fire(player, value)
	Output.fatalAssert(tostring(self) == "ServerBridge", "Fire called with . instead of :")
	local v

	if typeof(player) == "Instance" then
		if player:IsA("Player") then
			v = PlayerContainers.Single(player)
		else
			Output.fatal("non-player instance passed into :Fire()")
		end
	else
		if typeof(player) == "nil" then
			Output.fatal("target parameter passed into ServerBridge:Fire() is nil")
		end
		Output.typecheck("table", "Fire", "target", player)
		v = player
	end

	if self._outboundMiddleware ~= nil then
		local v2 = value

		for _, fn in self._outboundMiddleware do
			local result = fn(v2)
			if typeof(result) ~= "table" then
				Output.silent(
					string.format(
						"Outbound middleware on bridge %* did not return a table; ignoring the return.",
						self._name
					)
				)
			else
				v2 = result
			end
		end

		if self.Logging then
			local text = string.format(
				Constants.SERVER_FIRE_LOG,
				self._name,
				if v.kind == "all" then "{all}" elseif v.kind == "single" then v.value.Name else TableKit.ToArrayString(v.value),
				toStringData(v2),
				RemotePacketSizeCounter.GetDataByteSize(v2)
			)
			Output.log(text)
		end

		ServerProcess.addToQueue(v, self._identifier, v2)
	else
		if self.Logging and self.Logging then
			local text = string.format(
				Constants.SERVER_FIRE_LOG,
				self._name,
				if v.kind == "all" then "{all}" elseif v.kind == "single" then v.value.Name else TableKit.ToArrayString(v.value),
				toStringData(value),
				RemotePacketSizeCounter.GetDataByteSize(value)
			)
			Output.log(text)
		end

		ServerProcess.addToQueue(v, self._identifier, value)
	end
end

return function(name: string)
	local self = setmetatable({
		_identifier = ServerIdentifiers.ref(name),
		_outboundMiddleware = nil,
		_inboundMiddleware = nil,

		_name = name,
		Logging = false,

		OnServerInvoke = function() end,
		RateLimitActive = false,
		_maxRate = 500,

		_rateMap = {},
		_overflowFunction = function(): boolean
			return false
		end,
	}, class2)

	ServerProcess.registerBridge(self._identifier)

	ServerProcess.connect(self._identifier, function(p, list)
		if typeof(list) ~= "table" then
			return
		end
		if self.OnServerInvoke ~= nil and list[1] == ServerIdentifiers.ref("REQUEST") then
			local item = list[2]
			local result = self.OnServerInvoke(p, list[3])
			self:Fire(p, { ServerIdentifiers.ref("REQUEST"), item, result })
		end
	end)

	return self
end