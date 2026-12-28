local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")
local npcModels = ReplicatedStorage.chapter.NPCs_Shared.Resources.NPCModels

local BaseNavNPC_Client = require(npcs_Shared.AIClasses.BaseNavNPC_Client)

local zombieGui = game:GetService("ReplicatedStorage").chapter:WaitForChild("ZombieGui")

local NaniteClient = {}
NaniteClient._ClassName = script.Name
NaniteClient.__index = NaniteClient
setmetatable(NaniteClient, BaseNavNPC_Client)

function NaniteClient.new(p)
	local baseNavNPC_Client = BaseNavNPC_Client.new(p)
	setmetatable(baseNavNPC_Client, NaniteClient)

	baseNavNPC_Client.AnimationInfo.Idle = { Id = "rbxassetid://5867073404", Priority = Enum.AnimationPriority.Core }
	baseNavNPC_Client.AnimationInfo.Walk = { Id = "rbxassetid://5867050709", Priority = Enum.AnimationPriority.Idle }
	baseNavNPC_Client.AnimationInfo.Attack = {
		Id = "rbxassetid://14843158662",
		Priority = Enum.AnimationPriority.Movement,
	}
	baseNavNPC_Client.AnimationInfo.Stunned = {
		Id = "rbxassetid://4794760171",
		Priority = Enum.AnimationPriority.Action,
	}
	baseNavNPC_Client.AnimationInfo.Death = {
		Id = "rbxassetid://5867116341",
		Priority = Enum.AnimationPriority.Action2,
	}

	baseNavNPC_Client.BaseModel = npcModels.NanoMite
	baseNavNPC_Client.HealthBarName = "NanoMite"

	return baseNavNPC_Client
end

function NaniteClient:ShowTarget()
	print("Showing Target!")
	self.GUI = zombieGui:Clone()
	self.GUI.Parent = self.HRP
end

function NaniteClient:Kill()
	if self.GUI then
		self.GUI:Destroy()
		self.GUI = nil
	end
	BaseNavNPC_Client.Kill(self)
end

return NaniteClient