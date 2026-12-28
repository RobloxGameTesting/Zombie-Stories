local Types = require("./Types")
local PlayerContainers = require("@self/PlayerContainers")
local ServerBridge = require("@self/ServerBridge")
local ServerIdentifiers = require("@self/ServerIdentifiers")
local ServerProcess = require("@self/ServerProcess")

local Src = {}

function Src.start()
	ServerProcess.start()
	ServerIdentifiers.start()
end

function Src.makeBridge(p: string)
	return ServerBridge(p)
end

function Src.ser(p: string)
	return ServerIdentifiers.ser(p)
end

function Src.deser(p: string)
	return ServerIdentifiers.deser(p)
end

function Src.makeIdentifier(p: string)
	return ServerIdentifiers.ref(p)
end

function Src.playerContainers()
	return PlayerContainers
end

function Src.invalidPlayerhandler(invalidPlayerFunction)
	ServerProcess.setInvalidPlayerFunction(invalidPlayerFunction)
end

return Src