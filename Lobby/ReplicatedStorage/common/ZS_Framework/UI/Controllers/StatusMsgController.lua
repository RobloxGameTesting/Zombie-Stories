local PlayerDatabase = require("../../Data/PlayerDatabase")
local zap = require("@game/ReplicatedStorage/common/zap")
local HintSystem = require("@game/ReplicatedStorage/common/HintSystem")

local kinds = { [0] = "error", [1] = "success", [2] = "info" }

local function show(message: string, kind: number) -- 1 equivalent call inferred from this helper
	HintSystem:Show(message, nil, { kind = kinds[kind] or "info" })
end

zap.StatusMessage.On(function(player)
	show(player.message, player.type) -- inferred equivalent call
end)
PlayerDatabase.Signals.StatusMessage:Connect(show)

return {}