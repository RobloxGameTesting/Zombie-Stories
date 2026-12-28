local Psychosis = {}

Psychosis.DisplayName = "Hardware (Overclocked)"
Psychosis.Color = Color3.fromRGB(255, 0, 60)
Psychosis.Description = [[
[Applies to Errata Only]
-Max Stacks: 100
-Cannot drop below 50 stacks.
-Gain 1 stack every 3s.
-Damage +15%, swing stamina cost -40%, movement speed +5%.
-For every stack from 50 to 85,
·Damage +1.3% (max +45%)
·Swing stamina cost -1.7% (max -60%)
·Movement speed +0.6% (max +20%)
-At 85 stacks: enter Cyberpsycho State.]]

Psychosis.From = 50
Psychosis.RampTo = 85

Psychosis.Buffs = {
	Damage = { 0.15, 0.6 },
	StaminaCostMult = { 0.6, 0 },
	Speed = { 0.05, 0.25 },
}
Psychosis.BurnPerSwing = 2

Psychosis.Gain = { Swing = 2, Kill = 3 }

Psychosis.BlockLock = 85
Psychosis.SwapLock = 85
Psychosis.ScrambleFrom = 85

Psychosis.Glitch = { From = 50, Min = 0.6, Max = 0.95 }

Psychosis.Floor = 50
Psychosis.CreepInterval = 3
Psychosis.CreepAmount = 1

function Psychosis.enter(self)
	self._creep = 0
	self:_startTimer(0)
end

function Psychosis.arm(self, _: number)
	self:_startTimer(0)
end

function Psychosis.onTimer(_) end

function Psychosis.tick(self, dt: number)
	if self.suspended(self._target:GetEntity()) then
		return
	end

	self._creep = (self._creep or 0) + dt
	local v = self._creep // Psychosis.CreepInterval
	if v > 0 then
		self._creep -= v * Psychosis.CreepInterval
		self:_add(v * Psychosis.CreepAmount)
	end
end

return Psychosis