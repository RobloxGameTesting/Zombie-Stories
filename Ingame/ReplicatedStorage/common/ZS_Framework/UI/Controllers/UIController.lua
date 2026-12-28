local Players = game:GetService("Players")

local PlayerDatabase = require("../../Data/PlayerDatabase")

task.spawn(function()
	while not Players.LocalPlayer:FindFirstChild("PlayerGui") do
		task.wait(0.1)
	end

	PlayerDatabase.PlayerGui:set(Players.LocalPlayer:FindFirstChild("PlayerGui"))
end)

return {}