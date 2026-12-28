local Red = require(game.ReplicatedStorage.Packages.Red)
local Guard = require(game.ReplicatedStorage.Packages.Guard)

local fn = Guard.Or(Guard.Vector3, Guard.Or(Guard.Instance, Guard.String))

return Red.SharedEvent("LookAt", function(p)
	return fn(p)
end)