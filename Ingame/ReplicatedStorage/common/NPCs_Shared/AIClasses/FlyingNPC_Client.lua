local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")

local BaseNPCv2_Client = require(npcs_Shared.AIClasses.BaseNPCv2_Client)

local FlyingNPCClient = {}
FlyingNPCClient._ClassName = script.Name
FlyingNPCClient.__index = FlyingNPCClient
setmetatable(FlyingNPCClient, BaseNPCv2_Client)

FlyingNPCClient.GroundPositionCorrectionDisabled = true

function FlyingNPCClient.new(p)
	local baseNPCv2_Client = BaseNPCv2_Client.new(p)
	setmetatable(baseNPCv2_Client, FlyingNPCClient)

	return baseNPCv2_Client
end

function FlyingNPCClient:GiveMoverData(linearVelocityTarget: Vector3, rotationalVelocityTarget: Vector3)
	self.LinearVelocityTarget = linearVelocityTarget
	self.RotationalVelocityTarget = rotationalVelocityTarget
end

function FlyingNPCClient:_GiveOrientation(alignDirection: CFrame)
	self.AlignDirection = alignDirection
end

return FlyingNPCClient