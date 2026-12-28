local Red = require(game.ReplicatedStorage.Packages.Red)
local Guard = require(game.ReplicatedStorage.Packages.Guard)

return Red.SharedEvent("PlayerStateEvent", function(p)
	return p
end)