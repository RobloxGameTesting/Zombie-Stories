local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")
local npcModels = ReplicatedStorage.chapter.NPCs_Shared.Resources.NPCModels

local BaseNavNPC_Client = require(npcs_Shared.AIClasses.BaseNavNPC_Client)

local zombieGui = game:GetService("ReplicatedStorage").chapter:WaitForChild("ZombieGui")

local ZTZombieClient = {}
ZTZombieClient._ClassName = script.Name
ZTZombieClient.__index = ZTZombieClient
setmetatable(ZTZombieClient, BaseNavNPC_Client)

function ZTZombieClient.new(p)
	local baseNavNPC_Client = BaseNavNPC_Client.new(p)
	setmetatable(baseNavNPC_Client, ZTZombieClient)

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

	baseNavNPC_Client.BaseModel = npcModels.ZT_Zombie
	baseNavNPC_Client.HealthBarName = "Zombie"

	return baseNavNPC_Client
end

function ZTZombieClient:ShowTarget()
	print("Showing Target!")
	self.GUI = zombieGui:Clone()
	self.GUI.Parent = self.HRP
end

function ZTZombieClient:Kill()
	if self.GUI then
		self.GUI:Destroy()
		self.GUI = nil
	end
	BaseNavNPC_Client.Kill(self)
end

function ZTZombieClient:Crawl()
	local hrp = self.HRP

	if not self.RootJoint then
		local motor6D = hrp:FindFirstChildOfClass("Motor6D")
		if not motor6D then
			return
		end
		self.RootJoint = motor6D
	end

	local rootJoint = self.RootJoint

	if rootJoint then
		rootJoint.C0 = CFrame.new(0, -2, 0) * CFrame.Angles(math.rad(-90), 0, 0)
	end
end

function ZTZombieClient:Uncrawl()
	local hrp = self.HRP

	if not self.RootJoint then
		local motor6D = hrp:FindFirstChildOfClass("Motor6D")
		if not motor6D then
			return
		end
		self.RootJoint = motor6D
	end

	local rootJoint = self.RootJoint
	if rootJoint then
		rootJoint.C0 = CFrame.new()
	end
end

return ZTZombieClient