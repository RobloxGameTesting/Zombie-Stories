local ReplicatedStorage = game:GetService("ReplicatedStorage")

local zap = require("@game/ReplicatedStorage/common/zap")
local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

zap.InitGameState.On(function(data)
	GameState.Data = data

	for k, signal in GameState.Signals do
		if typeof(signal) == "table" and signal.Fire then
			signal:Fire(GameState.Data[k])
		else
			for k2, value in signal do
				if typeof(value) == "table" and value.Fire then
					value:Fire(GameState.Data[k][k2])
				end
			end
		end
	end
end)

zap.SetGameStateKey.On(function(player)
	GameState.Data[player.Key] = player.Value
	if GameState.Signals[player.Key] then
		GameState.Signals[player.Key]:Fire(player.Value)
	else
		warn("GameStateController: SetGameStateKey - No signal for key:", player.Key)
	end
end)

zap.SetGameStateVariable.On(function(player)
	GameState.Data.Variables[player.Key] = player.Value
	if GameState.Signals.Variables[player.Key] then
		GameState.Signals.Variables[player.Key]:Fire(player.Value)
	else
		warn("GameStateController: SetGameStateVariable - No signal for variable key:", player.Key)
	end
end)

return {}