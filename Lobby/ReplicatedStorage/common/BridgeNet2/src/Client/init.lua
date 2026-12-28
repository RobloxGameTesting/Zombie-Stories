local ClientBridge = require("@self/ClientBridge")
local ClientIdentifiers = require("@self/ClientIdentifiers")
local ClientProcess = require("@self/ClientProcess")
local Types = require("./Types")

local Src = {}

function Src.start()
	ClientProcess.start()
	ClientIdentifiers.start()
end

function Src.ser(p)
	return ClientIdentifiers.ser(p)
end

function Src.deser(p)
	return ClientIdentifiers.deser(p)
end

function Src.makeIdentifier(p: string, p2: number?)
	return ClientIdentifiers.ref(p, p2)
end

function Src.makeBridge(p: string)
	return ClientBridge(p)
end

return Src