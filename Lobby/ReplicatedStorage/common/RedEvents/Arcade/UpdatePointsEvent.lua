local Red = require(game.ReplicatedStorage.Packages.Red)
local Guard = require(game.ReplicatedStorage.Packages.Guard)

return Red.SharedSignalEvent("UpdatePointsEvent", function(p)
	return p
end)