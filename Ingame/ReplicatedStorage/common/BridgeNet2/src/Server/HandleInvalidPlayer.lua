local Output = require("../Utilities/Output")

return function(player)
	Output.warn(string.format(
		"Player %*:%* sent an invalid packet. Likely exploiter- or something interacted with the internal BridgeNet API.",
		player.Name,
		player.UserId
	))
end