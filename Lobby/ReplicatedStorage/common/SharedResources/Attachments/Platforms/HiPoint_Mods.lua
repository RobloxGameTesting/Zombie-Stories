local AttachmentProperties = require(script.Parent.Parent:WaitForChild("AttachmentProperties"))

local BasePistol = require("./BasePistol")

local clone = table.clone(BasePistol)
clone[4] = table.clone(BasePistol[4])
clone[4].PotentialAttachments = table.clone(BasePistol[4].PotentialAttachments)
table.insert(clone[4].PotentialAttachments, AttachmentProperties.HiPoint_SPARK)

return clone