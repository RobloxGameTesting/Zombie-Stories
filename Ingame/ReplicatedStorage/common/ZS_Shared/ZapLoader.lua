local RunService = game:GetService("RunService")
local isServer = RunService:IsServer()

if isServer then
	local _ServerScriptService = game:GetService("ServerScriptService")
	return require("@game/ServerScriptService/common/zap")
end
local ReplicatedStorage = game:GetService("ReplicatedStorage")
return require("@game/ReplicatedStorage/common/zap")