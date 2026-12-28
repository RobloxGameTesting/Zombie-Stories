local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Red = require(ReplicatedStorage.Packages.Red)

local SafeKeypadPacket = require(ReplicatedStorage.common.SafeKeypadPacket)

return Red.SharedEvent("DEAHCH2Arena13Keypad", SafeKeypadPacket)