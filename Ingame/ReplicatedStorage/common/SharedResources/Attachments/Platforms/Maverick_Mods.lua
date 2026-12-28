local BaseShotgun = require("./BaseShotgun")

local clone = table.clone(BaseShotgun)
clone[4] = table.clone(BaseShotgun[4])
clone[4].PotentialAttachments = table.clone(BaseShotgun[4].PotentialAttachments)

return clone