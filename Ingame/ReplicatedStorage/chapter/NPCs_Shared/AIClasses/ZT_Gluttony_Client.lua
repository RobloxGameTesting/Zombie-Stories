local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ignore = workspace:WaitForChild("Ignore")

local npcs_Shared = ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local resources = npcs_Shared:WaitForChild("Resources")
local npcModels = ReplicatedStorage.chapter.NPCs_Shared.Resources.NPCModels

local BaseNavNPC_Client = require(npcs_Shared.AIClasses.BaseNavNPC_Client)

local ZTGluttonyClient = {}
ZTGluttonyClient._ClassName = script.Name
ZTGluttonyClient.__index = ZTGluttonyClient
setmetatable(ZTGluttonyClient, BaseNavNPC_Client)

function ZTGluttonyClient.new(p)
	local baseNavNPC_Client = BaseNavNPC_Client.new(p)
	setmetatable(baseNavNPC_Client, ZTGluttonyClient)

	baseNavNPC_Client.AnimationInfo.Idle = { Id = "rbxassetid://5867073404", Priority = Enum.AnimationPriority.Core }
	baseNavNPC_Client.AnimationInfo.Walk = { Id = "rbxassetid://5898590267", Priority = Enum.AnimationPriority.Idle }
	baseNavNPC_Client.AnimationInfo.Attack = {
		Id = "rbxassetid://14843193993",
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

	baseNavNPC_Client.BaseModel = npcModels.ZT_Gluttony
	baseNavNPC_Client.HealthBarName = "Gluttony Zombie"

	return baseNavNPC_Client
end

function ZTGluttonyClient.Init(p, ...)
	BaseNavNPC_Client.Init(p, ...)
	p.HealthBar.Parent = p.Model.Accessory
end

function ZTGluttonyClient:AttackHit(...)
	BaseNavNPC_Client.AttackHit(self, ...)
	local hp = self.HP
	self.HP = self.MaxHP
	self.ServerHP = self.HP
	if hp ~= self.HP then
		self.HealthChanged:Fire(self.HP)
	end
end

return ZTGluttonyClient