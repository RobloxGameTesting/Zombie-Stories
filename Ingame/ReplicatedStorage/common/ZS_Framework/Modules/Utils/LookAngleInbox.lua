local Players = game:GetService("Players")
local LatestLookAngles = require(script.Parent.LatestLookAngles)
local latestLookAngles = LatestLookAngles.new(function(resolve)
	return resolve.Parent == Players
end)

Players.PlayerRemoving:Connect(latestLookAngles.Remove)
require("@game/ReplicatedStorage/common/zap").LookAngleEvent.On(latestLookAngles.Push)

return latestLookAngles