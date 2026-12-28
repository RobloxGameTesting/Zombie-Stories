local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")
local npcModels = ReplicatedStorage.chapter.NPCs_Shared.Resources.NPCModels

local ZT_Zombie_Client = require(script.Parent.ZT_Zombie_Client)

local ZTGrayZombieClient = {}
ZTGrayZombieClient._ClassName = script.Name
ZTGrayZombieClient.__index = ZTGrayZombieClient
setmetatable(ZTGrayZombieClient, ZT_Zombie_Client)

function ZTGrayZombieClient.new(p)
	local ZT_Zombie_Client2 = ZT_Zombie_Client.new(p)
	setmetatable(ZT_Zombie_Client2, ZTGrayZombieClient)
	ZT_Zombie_Client2.BaseModel = npcModels.ZT_GrayZombie
	ZT_Zombie_Client2.HealthBarName = "Gray Zombie"
	return ZT_Zombie_Client2
end

return ZTGrayZombieClient