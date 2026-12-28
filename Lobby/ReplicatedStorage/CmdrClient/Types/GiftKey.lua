local Util = require("../Shared/Util")
local GiftCatalog = require(game.ReplicatedStorage.common.ZS_Shared.Data.GiftCatalog)

return function(registry)
	registry:RegisterType("giftKey", Util.MakeEnumType("GiftKey", GiftCatalog.Keys))
end