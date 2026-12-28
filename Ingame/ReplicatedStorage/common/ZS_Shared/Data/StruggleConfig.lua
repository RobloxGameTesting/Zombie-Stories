local StruggleConfig = {
	FirstSpawnDelay = 0.15,
	SpawnIntervalMin = 0.375,
	SpawnIntervalMax = 0.625,
	MaxTurkeys = 3,
	PopInTime = 0.075,
	Lifetime = 0.625,
	GamepadLifetime = 1.25,
	ExpirePenalty = 1,
	MinEscapeFraction = 0.9,
}

function StruggleConfig.PerfectTime(x: number)
	return StruggleConfig.FirstSpawnDelay + StruggleConfig.SpawnIntervalMin * math.max(x - 1, 0)
end

return StruggleConfig