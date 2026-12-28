local RunService = game:GetService("RunService")

local Client = require("@self/Client")
local PublicTypes = require("@self/PublicTypes")
local Server = require("@self/Server")
local NetworkUtils = require("@self/Utilities/NetworkUtils")
local Output = require("@self/Utilities/Output")

local isServer = RunService:IsServer()

task.spawn(function()
	if isServer then
		Server.start()
	else
		Client.start()
	end
end)

local Src = {
	ToHex = NetworkUtils.ToHex,
	ToReadableHex = NetworkUtils.ToReadableHex,
	FromHex = NetworkUtils.FromHex,
	CreateUUID = NetworkUtils.CreateUUID,
	NumberToBestForm = NetworkUtils.NumberToBestForm,

	ReferenceIdentifier = if isServer then Server.makeIdentifier else Client.makeIdentifier,
	Deserialize = if isServer then Server.deser else Client.deser,
	Serialize = if isServer then Server.ser else Client.ser,

	AllPlayers = Server.playerContainers().All,
	PlayersExcept = Server.playerContainers().Except,
	Players = Server.playerContainers().Players,

	ReferenceBridge = if isServer then Server.makeBridge else Client.makeBridge,
	ServerBridge = if isServer then Server.makeBridge else nil,
	ClientBridge = if not isServer then Client.makeBridge else nil,

	HandleInvalidPlayer = function(callback)
		Output.fatalAssert(isServer, "Cannot call from client")
		Server.invalidPlayerhandler(callback)
	end,
}

table.freeze(Src)

return Src