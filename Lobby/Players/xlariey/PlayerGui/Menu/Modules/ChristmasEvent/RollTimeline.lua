local RollTimeline = { Swaps = 12, Hold = 1.5, MaxPulses = 6, MaxScale = 2.2 }
RollTimeline.__index = RollTimeline

local list = { 0, 0, 0.15, 0.25, 0.4, 0.45 }
local byTier = { ZBucks = 1, Common = 2, Uncommon = 2, Charm = 3, Rare = 3, Epic = 4, Ultra = 5, Jackpot = 6 }

function RollTimeline.Pulses(p)
	if p.ZBucks and p.ZBucks >= 500 then
		return 2
	end
	return byTier[p.Tier] or 1
end

function RollTimeline.GlowStep(p, p2, p3): number
	return math.ceil(p * p3 / p2)
end

function RollTimeline.For(pulses)
	local segments = {}
	local sum = 0
	local self = setmetatable({ Pulses = pulses, Segments = segments }, RollTimeline)
	local function add(kind, length, index, filler) -- 8 equivalent calls inferred from this helper
		table.insert(segments, { Kind = kind, Start = sum, Length = length, Index = index, Filler = filler })
		sum += length
	end

	add("Haul", 0.55, nil, 0) -- inferred equivalent call
	add("Throw", 0.8, nil, 0) -- inferred equivalent call
	add("Settle", 0.3, nil, 0) -- inferred equivalent call

	for i = 1, RollTimeline.Swaps - 1 do
		add("Swap", 0.11 + 0.23 * ((i - 1) / (RollTimeline.Swaps - 2)) ^ 1.6, i, i) -- inferred equivalent call
	end
	self.PulseAt = sum
	for i = 1, pulses do
		add("Pulse", 0.66, i, RollTimeline.Swaps) -- inferred equivalent call
	end
	self.PulseLength = sum - self.PulseAt
	if list[pulses] > 0 then
		add("Hush", list[pulses], nil, RollTimeline.Swaps) -- inferred equivalent call
	end
	add("Collapse", 0.16, nil, RollTimeline.Swaps) -- inferred equivalent call
	self.BurstAt = sum
	add("Burst", 0.4) -- inferred equivalent call
	self.Length = sum
	return self
end

function RollTimeline:At(p)
	for _, segment in self.Segments do
		if p < segment.Start + segment.Length then
			return segment, math.clamp((p - segment.Start) / segment.Length, 0, 1)
		end
	end
	return { Kind = "Hold", Start = self.Length, Length = math.huge }, 1
end

local function peak(p, p2) -- 2 equivalent calls inferred from this helper
	local v = 1.35 + (RollTimeline.MaxScale - 1.35) * (p.Pulses - 1) / (RollTimeline.MaxPulses - 1)
	return 1 + (v - 1) * p2 / p.Pulses, 0.3 * (v - 1) / p.Pulses
end

local function rest(p, p2) -- 4 equivalent calls inferred from this helper
	if p2 == 0 then
		return 0.9
	end
	local v, v2 = peak(p, p2) -- inferred equivalent call
	return v - v2
end

function RollTimeline.Scale(p, p2, p3)
	local kind = p2.Kind
	if kind == "Swap" then
		return math.sin(math.pi * p3) * 0.35 + 0.85
	elseif kind == "Pulse" then
		local rest2 = rest(p, p2.Index - 1) -- inferred equivalent call
		local rest3 = rest(p, p2.Index) -- inferred equivalent call
		local peak2 = peak(p, p2.Index) -- inferred equivalent call
		if p3 < 0.36 then
			return rest2 + (peak2 - rest2) * (1 - (1 - p3 / 0.36) ^ 3)
		end
		local v = (p3 - 0.36) / 0.64
		return peak2 + (rest3 - peak2) * v * v * (3 - 2 * v)
	elseif kind == "Hush" then
		return rest(p, p.Pulses) -- inferred equivalent call
	elseif kind == "Collapse" then
		local rest2 = rest(p, p.Pulses) -- inferred equivalent call
		return rest2 + (0.05 - rest2) * p3 * p3
	elseif kind == "Burst" then
		local v = p3 - 1
		return math.max(0.05, RollTimeline.Hold * (1 + 3.2 * v ^ 3 + 2.2 * v ^ 2))
	elseif kind == "Hold" then
		return RollTimeline.Hold
	end
	return 1
end

function RollTimeline.Shake(p, p2, p3: number)
	if p2.Kind ~= "Pulse" then
		return 0
	end
	return p2.Index / p.Pulses * (0.3 + 0.7 * p.Pulses / RollTimeline.MaxPulses) * (1 - p3) ^ 1.5
end

function RollTimeline.Tension(p, p2, p3: number)
	local kind = p2.Kind
	if kind == "Pulse" then
		return (p2.Index - (1 - p3) ^ 3) / p.Pulses
	elseif kind == "Hush" or kind == "Collapse" then
		return 1
	elseif kind == "Burst" then
		return (1 - p3) ^ 2
	end
	return 0
end

function RollTimeline.Pitch(x)
	return 0.8 + 1.1 * (x - 1) / (RollTimeline.Swaps - 1)
end

return RollTimeline