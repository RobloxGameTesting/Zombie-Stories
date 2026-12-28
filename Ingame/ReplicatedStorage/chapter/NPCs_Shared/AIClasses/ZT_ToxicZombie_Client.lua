local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")
local npcModels = ReplicatedStorage.chapter.NPCs_Shared.Resources.NPCModels

local ZT_Zombie_Client = require(script.Parent.ZT_Zombie_Client)

local ZTToxicZombieClient = {}
ZTToxicZombieClient._ClassName = script.Name
ZTToxicZombieClient.__index = ZTToxicZombieClient
setmetatable(ZTToxicZombieClient, ZT_Zombie_Client)

function ZTToxicZombieClient.new(p)
	local ZT_Zombie_Client2 = ZT_Zombie_Client.new(p)
	setmetatable(ZT_Zombie_Client2, ZTToxicZombieClient)

	ZT_Zombie_Client2.AnimationInfo.Walk = { Id = "rbxassetid://14850126502", Priority = Enum.AnimationPriority.Idle }
	ZT_Zombie_Client2.AnimationInfo.Attack = {
		Id = "rbxassetid://14850124894",
		Priority = Enum.AnimationPriority.Movement,
	}

	ZT_Zombie_Client2.BaseModel = npcModels.ZT_ToxicZombie
	ZT_Zombie_Client2.HealthBarName = "Toxic Zombie"
	return ZT_Zombie_Client2
end

function ZTToxicZombieClient:Regen(hp)
	self.HP = hp
	self:OnHPChanged()
end

return ZTToxicZombieClient