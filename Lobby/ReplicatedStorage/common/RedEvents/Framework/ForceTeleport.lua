local Red = require(game.ReplicatedStorage.Packages.Red)
local Guard = require(game.ReplicatedStorage.Packages.Guard)

local fn = Guard.Or(Guard.Vector3, Guard.CFrame)

return Red.SharedSignalEvent("ForceTeleport", function(p)
	return fn(p)
end)