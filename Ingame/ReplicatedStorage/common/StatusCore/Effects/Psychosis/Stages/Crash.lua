local RunService = game:GetService("RunService")

local Crash = {}

Crash.DisplayName = "HARDWARE FAILURE [CYBERWARE BREAKDOWN]"
Crash.Color = Color3.fromRGB(120, 120, 130)
Crash.Description = [[
[Applies to Errata Only]
-Lasts 12s.
-Lose 8 health per second, down to 10.
-Movement speed -60%.
-Stamina emptied.
-Cannot block.
-Cannot gain stacks.]]

Crash.ShowPotency = false

Crash.From = 100
Crash.Duration = 12
Crash.RebootTo = 50

Crash.Buffs = {
	Damage = { 0, 0 },
	StaminaCostMult = { 1, 1 },
	Speed = { -0.6, -0.6 },
}
Crash.BurnPerSwing = 1

Crash.Gain = { Swing = 0, Kill = 0 }

Crash.BlockLock = 100
Crash.SwapLock = nil
Crash.ScrambleFrom = nil
Crash.DrainPerSecond = 8
Crash.HealthLeft = 10

Crash.Glitch = nil

Crash.Floor = 100

function Crash.enter(self)
	self._drain = 0
	self:_startTimer(Crash.Duration)
end

function Crash.arm(_, _: number) end

function Crash.onTimer(self): boolean
	self:_suspendAt(Crash.RebootTo)
	return false
end

function Crash.tick(self, dt: number)
	local target = self._target
	if target:GetKind() ~= "Player" then
		return
	end
	self._drain = (self._drain or 0) + Crash.DrainPerSecond * dt
	if self._drain < 1 then
		return
	end
	local entity = target:GetEntity()
	local min = math.min(math.floor(self._drain), (entity.HP or 0) - Crash.HealthLeft)
	self._drain %= 1
	if min > 0 then
		entity:Damage(min, { statusName = self.Name, fromStatus = true }, false, true)
	end
end

function Crash.onClientEnter(object)
	if RunService:IsServer() then
		return
	end
	local GlitchVisuals = require(script.Parent.Parent.Parent.Parent.Visuals.GlitchVisuals)
	GlitchVisuals.crash(object:TimeLeft())

	local success, LocalPlayerController = pcall(
		require,
		game.ReplicatedStorage.common.ZS_Framework.Modules.Controllers.LocalPlayerController
	)
	if success then
		LocalPlayerController:DrainStamina(LocalPlayerController:GetStamina(), 0)
	end
end

return Crash