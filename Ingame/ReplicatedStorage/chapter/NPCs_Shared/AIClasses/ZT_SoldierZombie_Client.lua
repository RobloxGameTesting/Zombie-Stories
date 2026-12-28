local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")
local npcModels = ReplicatedStorage.chapter.NPCs_Shared.Resources.NPCModels

local ZT_Zombie_Client = require(script.Parent.ZT_Zombie_Client)

local ZTSoldierZombieClient = {}
ZTSoldierZombieClient._ClassName = script.Name
ZTSoldierZombieClient.__index = ZTSoldierZombieClient
setmetatable(ZTSoldierZombieClient, ZT_Zombie_Client)

function ZTSoldierZombieClient.new(p)
	local ZT_Zombie_Client2 = ZT_Zombie_Client.new(p)
	setmetatable(ZT_Zombie_Client2, ZTSoldierZombieClient)
	ZT_Zombie_Client2.BaseModel = npcModels.ZT_SoldierZombie
	ZT_Zombie_Client2.HealthBarName = "Soldier Zombie"
	return ZT_Zombie_Client2
end

return ZTSoldierZombieClient