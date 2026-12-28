local CandyPickupsModel = {}

CandyPickupsModel.Drop = {
	Size = 2.2,
	MaxDistance = 120,
	GlowScale = 1.6,
	GlowColor = { 255, 150, 40 },
	GlowTransparency = 0.7,
	GlowTransparencyNear = 0.5,
	BobAmplitude = 0.25,
	BobPeriod = 1.4,
	WobbleDegrees = 7,
	WobblePeriod = 2.1,
	MagnetScale = 1.15,
	MagnetTime = 0.15,
	MagnetSpeed = 18,
	HoldDistance = 1.5,
	HoldHeight = 0.5,
	PulseLow = 1.15,
	PulseHigh = 1.22,
	PulseHalf = 0.4,
	RingTransparency = 0.45,
	WaitTimeout = 1.5,
	ShakeTime = 0.25,
	ShakePixels = 6,
	ErrorColor = { 255, 93, 93 },
	FadeTime = 0.3,
	SlowBlink = 0.25,
	FastBlink = 0.125,
	FastBlinkAt = 2,
	FastBlinkScale = 0.8,
	MaxRendered = 120,
	CullBlinkTime = 2,
}

CandyPickupsModel.Flight = {
	Duration = 0.55,
	Lift = 0.35,
	EndSize = 32,
	EndSizePhone = 18,
	MaxStartSize = 56,
	MaxStartSizePhone = 30,
	Ghosts = 5,
	GhostInterval = 0.03,
	GhostFrom = 0.45,
	GhostTo = 0.9,
	MaxConcurrent = 8,
	Stagger = 0.08,
}

CandyPickupsModel.Sound = {
	ReachCharacter = {
		Id = "rbxassetid://81770909542816",
		Volume = 0.5,
		MinInterval = 0.06,
	},

	CounterArrive = {
		Id = "rbxassetid://131065287089248",
		Volume = 0.6,
		BasePitch = 1,
		PitchStep = 0.05,
		PitchWindow = 0.6,
		MaxPitch = 1.3,
		MinInterval = 0.05,
	},

	CountTick = {
		Id = "rbxassetid://126765012229680",
		Volume = 0.5,
		BasePitch = 1,
		PitchStep = 0.03,
		PitchWindow = 0.4,
		MaxPitch = 1.5,
		MaxPerSecond = 12,
	},
}

function CandyPickupsModel.Ease(value: number): number
	local clamped = math.clamp(value, 0, 1)
	return clamped * clamped
end

function CandyPickupsModel.Lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function CandyPickupsModel.ControlPoint(p: number, p2: number, p3: number, p4: number, p5: number?)
	local length = math.sqrt((p3 - p) ^ 2 + (p4 - p2) ^ 2)
	return (p + p3) / 2, (p2 + p4) / 2 - length * (p5 or CandyPickupsModel.Flight.Lift)
end

function CandyPickupsModel.Bezier(
	p: number,
	p2: number,
	controlPoint: number,
	p3: number,
	p4: number,
	p5: number,
	t: number
): (number, number)
	local remaining = 1 - t
	return
		remaining * remaining * p + remaining * 2 * t * controlPoint + t * t * p4,
		remaining * remaining * p2 + remaining * 2 * t * p3 + t * t * p5
end

function CandyPickupsModel.FlightFrame(p, p2, p3, p4, p5, p6, p7)
	local clamped = math.clamp(p7 / CandyPickupsModel.Flight.Duration, 0, 1)
	local t = CandyPickupsModel.Ease(clamped)
	local controlPoint, v = CandyPickupsModel.ControlPoint(p, p2, p4, p5)
	local bezier, v2 = CandyPickupsModel.Bezier(p, p2, controlPoint, v, p4, p5, t)
	return bezier, v2, CandyPickupsModel.Lerp(p3, p6, t), clamped >= 1
end

function CandyPickupsModel.ProjectedSize(p: number, p2: number, p3: number, degrees: number, flag: boolean)
	local max = if flag then CandyPickupsModel.Flight.MaxStartSizePhone else CandyPickupsModel.Flight.MaxStartSize
	local v = if flag then CandyPickupsModel.Flight.EndSizePhone else CandyPickupsModel.Flight.EndSize
	if p2 <= 0 then
		return max
	end
	local value = p * p3 / (p2 * 2 * math.tan(math.rad(degrees) / 2))
	return math.clamp(value, math.min(v, max), max)
end

function CandyPickupsModel.GhostTransparency(x: number)
	local ghosts = CandyPickupsModel.Flight.Ghosts
	if ghosts <= 1 then
		return CandyPickupsModel.Flight.GhostFrom
	end
	return CandyPickupsModel.Lerp(
		CandyPickupsModel.Flight.GhostFrom,
		CandyPickupsModel.Flight.GhostTo,
		(x - 1) / (ghosts - 1)
	)
end

function CandyPickupsModel.Bob(x: number)
	return CandyPickupsModel.Drop.BobAmplitude * math.sin(2 * math.pi * x / CandyPickupsModel.Drop.BobPeriod)
end

function CandyPickupsModel.Wobble(x: number)
	return CandyPickupsModel.Drop.WobbleDegrees * math.sin(2 * math.pi * x / CandyPickupsModel.Drop.WobblePeriod)
end

function CandyPickupsModel.Pulse(x: number)
	local t = 0.5 - math.cos(math.pi * x / CandyPickupsModel.Drop.PulseHalf) * 0.5
	return CandyPickupsModel.Lerp(CandyPickupsModel.Drop.PulseLow, CandyPickupsModel.Drop.PulseHigh, t)
end

function CandyPickupsModel.CanPull(a: boolean?, b: boolean?): boolean
	return a ~= true and b ~= true
end

function CandyPickupsModel.Shake(x: number)
	if CandyPickupsModel.Drop.ShakeTime <= x then
		return 0
	end
	local remaining = 1 - x / CandyPickupsModel.Drop.ShakeTime
	return CandyPickupsModel.Drop.ShakePixels * remaining * math.sin(2 * math.pi * x / 0.0625)
end

function CandyPickupsModel.BlinkPhase(p: number, p2: number)
	if p > p2 then
		return true, 1
	end
	local flag = p <= CandyPickupsModel.Drop.FastBlinkAt
	local blink = if flag then CandyPickupsModel.Drop.FastBlink else CandyPickupsModel.Drop.SlowBlink
	local flag2 = math.floor(math.max(0, p) / blink) % 2 == 0
	return flag2, if flag then CandyPickupsModel.Drop.FastBlinkScale else 1
end

function CandyPickupsModel.Approach(p: number, p2: number): number
	return math.max(0, p - CandyPickupsModel.Drop.MagnetSpeed * p2)
end

function CandyPickupsModel.NextPitch(p: number?, p2: number?, p3: number, p4)
	local v = p4 or CandyPickupsModel.Sound.CounterArrive
	if p and p2 and p3 - p2 <= v.PitchWindow then
		return math.min(v.MaxPitch, p + v.PitchStep)
	end
	return v.BasePitch
end

function CandyPickupsModel.CanPlaySound(p: number?, p2: number, p3): boolean
	local v = p3 or CandyPickupsModel.Sound.CounterArrive
	return p == nil or p2 - p >= v.MinInterval
end

function CandyPickupsModel.CanTick(p: number?, p2: number): boolean
	return p == nil or p2 - p >= 1 / CandyPickupsModel.Sound.CountTick.MaxPerSecond - 1e-9
end

function CandyPickupsModel.IsMuted(kind: string?): boolean
	return kind == nil or kind == "" or kind == "rbxassetid://0"
end

function CandyPickupsModel.NewFlightQueue()
	return {
		Active = 0,
		NextStart = -math.huge,
	}
end

function CandyPickupsModel.ScheduleFlight(self, p: number, value: number?): (string, number)
	if self.Active >= CandyPickupsModel.Flight.MaxConcurrent then
		return "Instant", p
	end
	local max = math.max(p + (value or 0), self.NextStart)
	self.NextStart = max + CandyPickupsModel.Flight.Stagger
	self.Active += 1
	return "Fly", max
end

function CandyPickupsModel.FinishFlight(self)
	self.Active = math.max(0, self.Active - 1)
end

return CandyPickupsModel