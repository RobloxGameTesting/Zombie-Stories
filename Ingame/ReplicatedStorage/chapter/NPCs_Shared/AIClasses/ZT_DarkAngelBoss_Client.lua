local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")
local npcModels = ReplicatedStorage.chapter.NPCs_Shared.Resources.NPCModels

local ZT_Zombie_Client = require(script.Parent.ZT_Zombie_Client)

local ZTDarkAngelBossClient = {}
ZTDarkAngelBossClient._ClassName = script.Name
ZTDarkAngelBossClient.__index = ZTDarkAngelBossClient
setmetatable(ZTDarkAngelBossClient, ZT_Zombie_Client)

ZTDarkAngelBossClient.Name = "Dark Angel Boss"
ZTDarkAngelBossClient.MakeHealthBar = false

function ZTDarkAngelBossClient.new(p)
	local ZT_Zombie_Client2 = ZT_Zombie_Client.new(p)
	setmetatable(ZT_Zombie_Client2, ZTDarkAngelBossClient)
	ZT_Zombie_Client2.BaseModel = npcModels.ZT_DarkAngelBoss
	ZT_Zombie_Client2.HealthBarName = "Dominus Boss"
	return ZT_Zombie_Client2
end

return ZTDarkAngelBossClient