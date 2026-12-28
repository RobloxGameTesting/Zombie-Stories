local Red = require(game.ReplicatedStorage.Packages.Red)
local Guard = require(game.ReplicatedStorage.Packages.Guard)

return Red.Event("ChunkReceived", function(p)
	return Guard.Instance(p)
end)