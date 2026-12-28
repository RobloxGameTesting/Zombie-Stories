local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local isServer = RunService:IsServer()

local BaseStatus = require(script.Parent.Parent.Classes.BaseStatus)
local ViewmodelShake = require(script.Parent.Parent.Visuals.ViewmodelShake)

local Strain = BaseStatus.extend("Strain")

Strain.DisplayName = "Strain"
Strain.Icon = "rbxassetid://15331784439"
Strain.Description = [[
-Max Stacks: 99
-Each stack: Recoil +10%, Damage taken +5%.
-Lose 1/3 of current stacks every 10s (rounded up).
-Healing 10+ HP from a medkit clears all stacks.
-See Hellsing Arms .454's passives for how stacks are gained and the stamina cost.]]

Strain.Color = Color3.fromRGB(190, 40, 50)
Strain.DecayInterval = 10
Strain.DefaultDuration = Strain.DecayInterval
Strain.DefaultPotency = 1
Strain.PotencyCeiling = 99
Strain.StackMode = "Stack"

local function isFull(object): boolean -- 1 equivalent call inferred from this helper
	return object.Potency >= 5
end

Strain.StatModifiers = {
	RecoilMult = function(p)
		return 1 + 0.1 * p.Potency
	end,
	DamageTakenMult = function(p)
		return 1 + p.Potency * 0.05
	end,
}

function Strain:_refreshShake()
	if isServer or self._target:GetKind() ~= "Player" or self._target:GetEntity().Player ~= Players.LocalPlayer then
		return
	end
	ViewmodelShake.set(
		self.Name,
		if isFull(self) then 0.3 else 0.12 * self.Potency / 5 -- inferred equivalent call
	)
	if not self._shakeCleanup then
		self._shakeCleanup = true
		self:AddCleanup(function()
			ViewmodelShake.set(self.Name, 0)
		end)
	end
end

function Strain:OnApply()
	self:_refreshShake()
end

function Strain:OnReapply()
	self:_refreshShake()
end

function Strain:OnHealed(p: number, _)
	if not isServer or p < 10 then
		return
	end
	local result = rawget(self._target:GetEntity(), "__statusContainer")
	if result then
		result:Remove(self.Name)
	end
end

function Strain:_shedAmount(): number
	return math.ceil(self.Potency * (1 / 3))
end

function Strain:Update(p: number): boolean
	local result = BaseStatus.Update(self, p)
	if not result or not isServer then
		return false
	end
	if self.Potency <= 1 then
		return true
	end

	self:Refresh(self.DecayInterval)
	local shedAmount = self:_shedAmount()
	local result2 = rawget(self._target:GetEntity(), "__statusContainer")
	if result2 then
		result2:AddPotency(self.Name, -shedAmount)
	else
		self:AddPotency(-shedAmount)
	end
	return false
end

return Strain