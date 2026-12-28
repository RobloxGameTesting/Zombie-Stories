local FactorySettings = {}

FactorySettings.DisplayName = "Hardware (Factory Settings)"
FactorySettings.Color = Color3.fromRGB(255, 60, 90)
FactorySettings.Description = [[
[Applies to Errata Only]
-Max Stacks: 100
-For every stack up to 50,
·Damage +0.2% (max +10%)
·Swing stamina cost -0.4% (max -20%)
-Loses 2 stacks every 2s after 15s without gaining a stack.
-At 50 stacks, gain Hardware (Overlocked).]]

FactorySettings.From = 0
FactorySettings.RampTo = 50

FactorySettings.Buffs = {
	Damage = { 0, 0.1 },
	StaminaCostMult = { 1, 0.8 },
	Speed = { 0, 0 },
}
FactorySettings.BurnPerSwing = 1

FactorySettings.Gain = { Swing = 1, Kill = 2 }

FactorySettings.BlockLock = nil
FactorySettings.SwapLock = nil
FactorySettings.ScrambleFrom = nil

FactorySettings.Glitch = { From = 30, Min = 0.1, Max = 0.4 }

FactorySettings.Floor = 0
FactorySettings.GraceDuration = 15
FactorySettings.DecayInterval = 2
FactorySettings.DecayAmount = 2
FactorySettings.DecayFloor = 0

function FactorySettings.enter(object)
	FactorySettings.arm(object, FactorySettings.GraceDuration)
end

function FactorySettings.arm(self, graceDuration: number)
	self:_startTimer(if self.Potency > FactorySettings.DecayFloor then graceDuration else 0)
end

function FactorySettings.onTimer(self)
	self:_startTimer(FactorySettings.DecayInterval)
	local min = math.min(FactorySettings.DecayAmount, self.Potency - FactorySettings.DecayFloor)
	if min > 0 then
		self:_add(-min)
	end
end

function FactorySettings.tick(_, _: number) end

return FactorySettings