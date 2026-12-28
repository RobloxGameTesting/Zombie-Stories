local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Identifier = require(script.Parent.Identifier)
local Spawn = require(script.Parent.Parent.Spawn)
local Signal = require(script.Parent.Parent.Signal)

local Net = require(script.Parent.Net)

local function FireClient(p, player, ...)
	assert(RunService:IsServer(), "FireClient can only be called from the server")

	if p.Unreliable then
		Net.Server.SendUnreliableEvent(player, p.Id, table.pack(...))
	else
		Net.Server.SendReliableEvent(player, p.Id, table.pack(...))
	end
end

local function FireAllClients(p, ...)
	assert(RunService:IsServer(), "FireAllClients can only be called from the server")

	local args = table.pack(...)

	if p.Unreliable then
		for _, player in Players:GetPlayers() do
			Net.Server.SendUnreliableEvent(player, p.Id, args)
		end
	else
		for _, player in Players:GetPlayers() do
			Net.Server.SendReliableEvent(player, p.Id, args)
		end
	end
end

local function FireAllClientsExcept(p, Value, ...)
	assert(RunService:IsServer(), "FireAllClientsExcept can only be called from the server")

	local args = table.pack(...)

	if p.Unreliable then
		for _, player in Players:GetPlayers() do
			if player ~= Value then
				Net.Server.SendUnreliableEvent(player, p.Id, args)
			end
		end
	else
		for _, player in Players:GetPlayers() do
			if player ~= Value then
				Net.Server.SendReliableEvent(player, p.Id, args)
			end
		end
	end
end

local function FireClients(p, items, ...)
	assert(RunService:IsServer(), "FireClients can only be called from the server")

	local args = table.pack(...)

	if p.Unreliable then
		for _, item in items do
			Net.Server.SendUnreliableEvent(item, p.Id, args)
		end
	else
		for _, item in items do
			Net.Server.SendReliableEvent(item, p.Id, args)
		end
	end
end

local function FireFilteredClients(p, callback, ...)
	assert(RunService:IsServer(), "FireFilteredClients can only be called from the server")

	local args = table.pack(...)

	for _, player in Players:GetPlayers() do
		if callback(player) then
			if p.Unreliable then
				Net.Server.SendUnreliableEvent(player, p.Id, args)
			else
				Net.Server.SendReliableEvent(player, p.Id, args)
			end
		end
	end
end

local function FireServer(player, ...)
	assert(RunService:IsClient(), "FireServer can only be called from the client")

	local args = table.pack(...)

	if player.Unreliable then
		Net.Client.SendUnreliableEvent(player.Id, args)
	else
		Net.Client.SendReliableEvent(player.Id, args)
	end
end

local function SetServerListener(player, listener)
	assert(RunService:IsServer(), "SetServerListener can only be called from the server")

	player.Listener = listener
end

local function SetClientListener(p, listener)
	assert(RunService:IsClient(), "SetClientListener can only be called from the client")

	p.Listener = listener
end

local function OnServer(player, onSignal)
	assert(RunService:IsServer(), "OnServer can only be called from the server")

	return player.Signal:Connect(onSignal)
end

local function OnClient(p, onSignal)
	assert(RunService:IsClient(), "OnClient can only be called from the client")

	return p.Signal:Connect(onSignal)
end

local function SharedBaseEvent(name: string, unreliable: boolean) -- 2 equivalent calls inferred from this helper
	return {
		Id = Identifier.Shared(name):Await(),
		Unreliable = unreliable,
		FireClient = FireClient,
		FireAllClients = FireAllClients,
		FireAllClientsExcept = FireAllClientsExcept,
		FireClients = FireClients,
		FireFilteredClients = FireFilteredClients,
		FireServer = FireServer,
	}
end

local function SharedCallEvent(name, callback)
	local name2
	if typeof(name) ~= "string" then
		name2 = name
	else
		name2 = {
			Name = name,
			Unreliable = false,
		}
	end

	local sharedBaseEvent = SharedBaseEvent(name2.Name, name2.Unreliable or false) -- inferred equivalent call

	sharedBaseEvent.CallMode = "Call"

	sharedBaseEvent.SetServerListener = SetServerListener
	sharedBaseEvent.SetClientListener = SetClientListener

	sharedBaseEvent.Listener = nil

	if RunService:IsServer() then
		Net.Server.SetListener(sharedBaseEvent.Id, function(p, list)
			Spawn(
				function(p, ...)
					if sharedBaseEvent.Listener and pcall(callback, ...) then
						sharedBaseEvent.Listener(p, ...)
					end
				end,
				p,
				table.unpack(list)
			)
		end)
	else
		Net.Client.SetListener(sharedBaseEvent.Id, function(list)
			Spawn(function(...)
				if sharedBaseEvent.Listener and pcall(callback, ...) then
					sharedBaseEvent.Listener(...)
				end
			end, table.unpack(list))
		end)
	end

	return sharedBaseEvent
end

local function SharedSignalEvent(name, callback)
	local name2
	if typeof(name) ~= "string" then
		name2 = name
	else
		name2 = {
			Name = name,
			Unreliable = false,
		}
	end

	local sharedBaseEvent = SharedBaseEvent(name2.Name, name2.Unreliable or false) -- inferred equivalent call

	sharedBaseEvent.CallMode = "Signal"

	sharedBaseEvent.Signal = Signal()

	sharedBaseEvent.OnServer = OnServer
	sharedBaseEvent.OnClient = OnClient

	if RunService:IsServer() then
		Net.Server.SetListener(sharedBaseEvent.Id, function(p, list)
			Spawn(
				function(p, ...)
					if pcall(callback, ...) then
						sharedBaseEvent.Signal:Fire(p, ...)
					end
				end,
				p,
				table.unpack(list)
			)
		end)
	else
		Net.Client.SetListener(sharedBaseEvent.Id, function(list)
			Spawn(function(...)
				if pcall(callback, ...) then
					sharedBaseEvent.Signal:Fire(...)
				end
			end, table.unpack(list))
		end)
	end

	return sharedBaseEvent
end

return {
	SharedCallEvent = SharedCallEvent,
	SharedSignalEvent = SharedSignalEvent,
}