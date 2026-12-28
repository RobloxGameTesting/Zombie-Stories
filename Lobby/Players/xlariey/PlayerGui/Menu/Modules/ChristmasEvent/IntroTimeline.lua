local IntroTimeline = {}

IntroTimeline.Deck = 58.25
IntroTimeline.Z = 89.6
IntroTimeline.Touchdown = 2.9
IntroTimeline.Stop = 5.6
IntroTimeline.Cuts = { Slide = 2.7, Tree = 6 }
IntroTimeline.Title = 6.3
IntroTimeline.Length = 9.2

local v = 580 / (IntroTimeline.Stop - IntroTimeline.Touchdown)
local vectors = {
	Vector3.new(-1410, 205, 24),
	Vector3.new(-1200, 150, 62),
	Vector3.new(-774 - v * IntroTimeline.Touchdown / 3, 64, IntroTimeline.Z),
	Vector3.new(-774, IntroTimeline.Deck, IntroTimeline.Z),
}

function IntroTimeline.Position(x)
	if x < IntroTimeline.Touchdown then
		local ratio = math.max(0, x) / IntroTimeline.Touchdown
		local remaining = 1 - ratio
		return vectors[1] * (remaining * remaining * remaining)
			+ vectors[2] * (3 * remaining * remaining * ratio)
			+ vectors[3] * (3 * remaining * ratio * ratio)
			+ vectors[4] * (ratio * ratio * ratio)
	end
	local remaining = 1 - math.min(1, (x - IntroTimeline.Touchdown) / (IntroTimeline.Stop - IntroTimeline.Touchdown))
	return Vector3.new(-484 - remaining * 290 * remaining, IntroTimeline.Deck, IntroTimeline.Z)
end

function IntroTimeline.Speed(x): number
	return math.clamp((IntroTimeline.Stop - x) / (IntroTimeline.Stop - IntroTimeline.Touchdown), 0, 1)
end

function IntroTimeline.Direction(p: number)
	if IntroTimeline.Touchdown <= p then
		return Vector3.xAxis
	end
	local offset = IntroTimeline.Position(p + 1 / 60) - IntroTimeline.Position(p)

	local clamped = math.min(1, (IntroTimeline.Touchdown - p) / 0.9)
	return Vector3.new(offset.X, offset.Y * clamped, offset.Z).Unit
end

function IntroTimeline.Shot(x)
	if x < IntroTimeline.Cuts.Slide then
		return "Flyby", x / IntroTimeline.Cuts.Slide
	elseif x < IntroTimeline.Cuts.Tree then
		return "Slide", (x - IntroTimeline.Cuts.Slide) / (IntroTimeline.Cuts.Tree - IntroTimeline.Cuts.Slide)
	end
	return "Tree", math.min(1, (x - IntroTimeline.Cuts.Tree) / (IntroTimeline.Length - IntroTimeline.Cuts.Tree))
end

function IntroTimeline.Fade(x): number
	local function dip(x2, p): number -- 3 equivalent calls inferred from this helper
		return math.clamp(1 - math.abs(x - x2) / p, 0, 1)
	end
	return math.max(dip(0, 0.45), dip(IntroTimeline.Cuts.Tree, 0.22), dip(IntroTimeline.Length, 0.35)) -- inferred equivalent call
end

return IntroTimeline