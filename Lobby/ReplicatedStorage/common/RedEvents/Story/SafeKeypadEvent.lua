local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Red = require(ReplicatedStorage.Packages.Red)

local SafeKeypadPacket = require(ReplicatedStorage.common.SafeKeypadPacket)

return Red.SharedEvent("SafeKeypad", SafeKeypadPacket)