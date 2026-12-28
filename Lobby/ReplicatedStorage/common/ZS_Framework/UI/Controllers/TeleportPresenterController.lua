local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local ZSTeleport = ReplicatedFirst:FindFirstChild("ZSTeleport")
local teleportPresenter = ZSTeleport and ZSTeleport:FindFirstChild("TeleportPresenter")
if teleportPresenter and teleportPresenter:IsA("ModuleScript") then
	local success, result = pcall(require, teleportPresenter)
	if success and result and result.IsEnabled and result.IsEnabled() then
		local localPlayer = Players.LocalPlayer
		local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
		if not playerGui or not playerGui:FindFirstChild("ZSTeleportCard") then
			result.Arm("Generic")
		end

		TeleportService.TeleportInitFailed:Connect(function(player, p, p2)
			if player == Players.LocalPlayer then
				result.Dismiss("TeleportInitFailed: " .. tostring(p2 or p))
			end
		end)
	elseif not success then
		warn("[TeleportPresenter] Controller failed to load: " .. tostring(result))
	end
end

return {}