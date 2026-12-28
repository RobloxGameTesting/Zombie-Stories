local RunService = game:GetService("RunService")

local isServer = RunService:IsServer()

local BaseStatus = require(script.Parent.Parent.Classes.BaseStatus)
local Target = require(script.Parent.Parent.Runtime.Target)
local NPCRegistry = require(game.ReplicatedStorage.common.NPCRegistry)
local VFX = require(game.ReplicatedStorage.common.VFX)

local Hallow = BaseStatus.extend("Hallow")

Hallow.DisplayName = "Hallow"
Hallow.Icon = "rbxassetid://123060800771934"
Hallow.Description = "[Applies to Hellsing Arms .454 Only]\n-Max Stacks: 9\nfor every Stack:\n· Hellsing Arms .454 Damage +15%\n"

Hallow.Color = Color3.fromRGB(255, 235, 170)
Hallow.DefaultPotency = 1
Hallow.PotencyCeiling = 9
Hallow.StackMode = "Stack"

Hallow.BurstRadius = 18
Hallow.BurstMinDamage = 35
Hallow.BurstMaxDamage = 50
Hallow.BurstStun = 2
Hallow.BurstStacks = 3

function Hallow:_burst()
	local attachment = self._target:GetAttachment()
	if not attachment then
		return
	end
	local parentModule = require(script.Parent.Parent)
	local position = attachment.Position
	VFX.Play("Hallow/Burst", position, { Radius = self.BurstRadius, Color = self.Color })
	local entity = self._target:GetEntity()
	for _, nPC in NPCRegistry:GetAllNPCs() do
		local hrp = nPC.HRP
		if
			nPC == entity
			or not hrp
			or not hrp.Parent
			or nPC.IsDead
			or (nPC.HP or 0) <= 0
			or (hrp.Position - position).Magnitude > self.BurstRadius
		then
			continue
		end

		local result = rawget(nPC, "__statusContainer")
		local potency = 0
		if result then
			local result2 = result:Get(self.Name)
			if result2 then
				potency = result2.Potency
			end
		end

		if nPC.CanBeStunned == true and type(nPC.Stun) == "function" then
			nPC:Stun(self.BurstStun + potency * 0.25)
		end
		local product = self.BurstMaxDamage * (potency * 0.15 + 1)
		Target.forNPC(nPC):DealStatusDamage(self.Source, product, { wepID = self.WepID, statusName = self.Name })

		if not nPC.IsDead and (nPC.HP or 0) > 0 then
			parentModule.applyProc(self.Source, nPC, { Effect = self.Name, Potency = self.BurstStacks })
		end
	end
end

function Hallow:OnExpire()
	if not isServer or self.Potency < self.PotencyCeiling or not self._target:IsDead() then
		return
	end
	if self._target:GetKind() ~= "NPC" then
		return
	end
	local success, result = pcall(self._burst, self)
	if not success then
		warn("[Hallow] " .. tostring(result))
	end
end

return Hallow