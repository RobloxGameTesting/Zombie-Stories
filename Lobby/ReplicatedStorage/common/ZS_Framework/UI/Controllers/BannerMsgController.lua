local PlayerDatabase = require("../../Data/PlayerDatabase")
local zap = require("@game/ReplicatedStorage/common/zap")
local HintSystem = require("@game/ReplicatedStorage/common/HintSystem")

local function show(header: string, message: string, kind: number) -- 1 equivalent call inferred from this helper
	HintSystem:Show(message, nil, {
		header = header,
		kind = kind == 1 and "success" or "important",
	})
end

zap.BannerMessage.On(function(data)
	show(data.header, data.message, data.type) -- inferred equivalent call
end)
PlayerDatabase.Signals.BannerMessage:Connect(show)

return {}