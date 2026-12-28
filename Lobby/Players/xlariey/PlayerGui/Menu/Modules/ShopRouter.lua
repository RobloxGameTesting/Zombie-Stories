local LobbyUIFlags = require(script.Parent.LobbyUIFlags)

if LobbyUIFlags.Shop then
	return require(script.Parent.LobbyShop)
end

return require(script.Parent.FusionShop)