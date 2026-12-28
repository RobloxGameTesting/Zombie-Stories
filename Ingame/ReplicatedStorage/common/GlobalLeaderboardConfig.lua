local GlobalLeaderboardConfig = {}

GlobalLeaderboardConfig.ARCADE_MODES = {
	Swarm = {
		Wins = { accumulator = true },
	},
	Scavenge = {
		FastestTime = {
			accumulator = false,
			better = function(p, p2): boolean return not p or p == 0 or p > p2 end,
			ascending = true,
		},
	},
	Deadeye = {
		MostPoints = {
			accumulator = false,
			better = function(p, p2): boolean return not p or p < p2 end,
		},
	},
	GunGame = {
		FastestTime = {
			accumulator = false,
			better = function(p, p2): boolean return not p or p == 0 or p > p2 end,
			ascending = true,
		},
	},
	Survival = {
		TotalKills = { accumulator = true },
		FastestTime = {
			accumulator = false,
			better = function(p, p2): boolean return not p or p == 0 or p > p2 end,
			ascending = true,
		},
	},
	MinigunFiesta = {
		MostKills = {
			accumulator = false,
			better = function(p, p2): boolean return not p or p < p2 end,
		},
		TotalKills = { accumulator = true },
	},

	TurkeyHunt = {
		MostTurkeysKilled = {
			accumulator = false,
			better = function(p, p2): boolean return not p or p < p2 end,
		},
		MostTurkeyWins = { accumulator = true },
		MostHunterWins = { accumulator = true },
	},
}

GlobalLeaderboardConfig.ARCADE_PROGRESSION = {
	Level = {
		accumulator = false,
		better = function(p, p2): boolean return not p or p < p2 end,
		dataPath = { "Progression", "Arcade", "Level" },
	},
	PlayTime = {
		accumulator = true,
		dataPath = { "Progression", "Arcade", "PlayTime" },
	},
}

GlobalLeaderboardConfig.DIFFICULTIES = { "Easy", "Medium", "Hard", "Nightmare" }

function GlobalLeaderboardConfig.CreateArcadeLeaderboardStructure()
	local arcadeLeaderboardStructure = {}

	for k, arcadeMode in pairs(GlobalLeaderboardConfig.ARCADE_MODES) do
		arcadeLeaderboardStructure[k] = {}

		for k2, _ in pairs(arcadeMode) do
			arcadeLeaderboardStructure[k][k2] = {}
			for _, difficulty in ipairs(GlobalLeaderboardConfig.DIFFICULTIES) do
				arcadeLeaderboardStructure[k][k2][difficulty] = 0
			end
		end
	end

	return arcadeLeaderboardStructure
end

function GlobalLeaderboardConfig.GenerateArcadeConfigEntries()
	local arcadeConfigEntries = {}

	for k, arcadeMode in pairs(GlobalLeaderboardConfig.ARCADE_MODES) do
		arcadeConfigEntries[k] = {}

		for dsKey, v in pairs(arcadeMode) do
			table.insert(arcadeConfigEntries[k], {
				dsKey = dsKey,
				dataPath = { k, dsKey },
				accumulator = v.accumulator,
				better = v.better,
			})
		end
	end

	return arcadeConfigEntries
end

function GlobalLeaderboardConfig.GenerateArcadeProgressionConfigEntries()
	local arcadeProgressionConfigEntries = {}

	for dsKey, v in pairs(GlobalLeaderboardConfig.ARCADE_PROGRESSION) do
		table.insert(arcadeProgressionConfigEntries, {
			dsKey = dsKey,
			dataPath = v.dataPath,
			accumulator = v.accumulator,
			better = v.better,
		})
	end

	return arcadeProgressionConfigEntries
end

function GlobalLeaderboardConfig.GetArcadeProgressionStats()
	local arcadeProgressionStats = {}
	for arcadeProgressionStat, _ in pairs(GlobalLeaderboardConfig.ARCADE_PROGRESSION) do
		table.insert(arcadeProgressionStats, arcadeProgressionStat)
	end
	return arcadeProgressionStats
end

function GlobalLeaderboardConfig.GetArcadeStatsForMode(key)
	local arcadeStats = {}
	if GlobalLeaderboardConfig.ARCADE_MODES[key] then
		for arcadeStat, _ in pairs(GlobalLeaderboardConfig.ARCADE_MODES[key]) do
			table.insert(arcadeStats, arcadeStat)
		end
	end
	return arcadeStats
end

local set = { Swarm = true, Scavenge = true }

function GlobalLeaderboardConfig.GetAllArcadeModes()
	local allArcadeModes = {}
	for allArcadeMode, _ in pairs(GlobalLeaderboardConfig.ARCADE_MODES) do
		if not set[allArcadeMode] then
			table.insert(allArcadeModes, allArcadeMode)
		end
	end
	return allArcadeModes
end

function GlobalLeaderboardConfig.IsArcadeAscendingMode(kind: string, key)
	if key then
		if kind == "Arcade" then
			local entry = GlobalLeaderboardConfig.ARCADE_PROGRESSION[key]
			if entry and entry.ascending ~= nil then
				return entry.ascending
			end
		else
			local arcadeMode = GlobalLeaderboardConfig.ARCADE_MODES[kind]
			local v = arcadeMode and arcadeMode[key]
			if v and v.ascending ~= nil then
				return v.ascending
			end
		end
	end
	return kind == "GunGame"
end

GlobalLeaderboardConfig.MODES = GlobalLeaderboardConfig.ARCADE_MODES
GlobalLeaderboardConfig.CreateDefaultLeaderboardStructure = GlobalLeaderboardConfig.CreateArcadeLeaderboardStructure
GlobalLeaderboardConfig.GenerateConfigEntries = GlobalLeaderboardConfig.GenerateArcadeConfigEntries
GlobalLeaderboardConfig.GetStatsForMode = GlobalLeaderboardConfig.GetArcadeStatsForMode
GlobalLeaderboardConfig.GetAllModes = GlobalLeaderboardConfig.GetAllArcadeModes
GlobalLeaderboardConfig.IsAscendingMode = GlobalLeaderboardConfig.IsArcadeAscendingMode

return GlobalLeaderboardConfig