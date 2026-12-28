local Burnout = {}

Burnout.DisplayName = "HARDWARE FAILURE [REBOOTING]"
Burnout.Color = Color3.fromRGB(90, 90, 100)
Burnout.Description = [[
[Applies to Errata Only]
-Lasts 18s.
-Cannot gain stacks.]]

Burnout.ShowPotency = false

Burnout.From = 101
Burnout.Duration = 18

Burnout.Buffs = {
	Damage = { 0, 0 },
	StaminaCostMult = { 1, 1 },
	Speed = { 0, 0 },
}
Burnout.BurnPerSwing = 1

Burnout.Gain = { Swing = 0, Kill = 0 }

Burnout.BlockLock = nil
Burnout.SwapLock = nil
Burnout.ScrambleFrom = nil

Burnout.Glitch = nil

Burnout.Floor = 101

function Burnout.enter(self)
	self:_startTimer(Burnout.Duration)
end

function Burnout.arm(_, _: number) end

function Burnout.onTimer(_): boolean
	return true
end

function Burnout.tick(_, _: number) end

return Burnout