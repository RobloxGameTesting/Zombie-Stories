local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")

local BaseNPCv2_Client = require(npcs_Shared.AIClasses.BaseNPCv2_Client)

local WalkingNPCClient = {}
WalkingNPCClient._ClassName = script.Name
WalkingNPCClient.__index = WalkingNPCClient
setmetatable(WalkingNPCClient, BaseNPCv2_Client)

WalkingNPCClient.Name = "WalkingNPC"

function WalkingNPCClient.new(p)
	local baseNPCv2_Client = BaseNPCv2_Client.new(p)
	setmetatable(baseNPCv2_Client, WalkingNPCClient)
	return baseNPCv2_Client
end

return WalkingNPCClient