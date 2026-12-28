local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")
local npcModels = ReplicatedStorage.chapter.NPCs_Shared.Resources.NPCModels

local ZT_Zombie_Client = require(script.Parent.ZT_Zombie_Client)

local ZTSkeletonZombieClient = {}
ZTSkeletonZombieClient._ClassName = script.Name
ZTSkeletonZombieClient.__index = ZTSkeletonZombieClient
setmetatable(ZTSkeletonZombieClient, ZT_Zombie_Client)

function ZTSkeletonZombieClient.new(p)
	local ZT_Zombie_Client2 = ZT_Zombie_Client.new(p)
	setmetatable(ZT_Zombie_Client2, ZTSkeletonZombieClient)
	ZT_Zombie_Client2.BaseModel = npcModels.ZT_SkeletonZombie
	ZT_Zombie_Client2.HealthBarName = "Skeleton Zombie"
	return ZT_Zombie_Client2
end

return ZTSkeletonZombieClient