local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local isServer = RunService:IsServer()

local BaseStatus = require(script.Parent.BaseStatus)
local Types = require(script.Parent.Parent.Types)

local MovementModifierStatus = BaseStatus.extend("MovementModifierStatus")

MovementModifierStatus.SpeedPerPotency = 0
MovementModifierStatus.MaxSpeedDelta = 1

local v

function MovementModifierStatus:_recompute()
	local speedMult = self.Potency * self.SpeedPerPotency
	self.SpeedMult = math.clamp(speedMult, -self.MaxSpeedDelta, self.MaxSpeedDelta)
	self:_refreshLocalWalkspeed()
end

function MovementModifierStatus:_refreshLocalWalkspeed()
	if isServer then
		return
	end
	local target = self._target
	if target:GetKind() ~= "Player" or target:GetEntity().Player ~= Players.LocalPlayer then
		return
	end
	if not v then
		local success, LocalPlayerController = pcall(
			require,
			game.ReplicatedStorage.common.ZS_Framework.Modules.Controllers.LocalPlayerController
		)
		v = success and LocalPlayerController or nil
	end
	if v then
		v:UpdateCurrentWeapon()
	end
end

function MovementModifierStatus:OnApply()
	self:_recompute()
end

function MovementModifierStatus:OnReapply()
	self:_recompute()
end

function MovementModifierStatus:OnPotencyChanged()
	self:_recompute()
end

function MovementModifierStatus:OnExpire()
	self.SpeedMult = 0
	self:_refreshLocalWalkspeed()
end

return MovementModifierStatus