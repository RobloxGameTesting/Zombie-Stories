local MonthlyLeaderboardConfig = {}

MonthlyLeaderboardConfig.TrackingEnabled = true

MonthlyLeaderboardConfig.CATEGORIES = {
	{
		Key = "ZK",
		Field = "ZK",
		Title = "MOST ZOMBIE KILLS",
		Scope = "Story",
	},
	{
		Key = "ZHK",
		Field = "ZHK",
		Title = "MOST HEADSHOTS",
		Scope = "Story",
	},
	{
		Key = "MC",
		Field = "MC",
		Title = "MOST MISSIONS",
		Scope = "Story",
	},
	{
		Key = "QC",
		Field = "QC",
		Title = "MOST QUESTS",
		Scope = "All",
	},
}

MonthlyLeaderboardConfig.FACE_ORDER = { "ZK", "ZHK", "MC", "QC" }

local list = {
	"JANUARY",
	"FEBRUARY",
	"MARCH",
	"APRIL",
	"MAY",
	"JUNE",
	"JULY",
	"AUGUST",
	"SEPTEMBER",
	"OCTOBER",
	"NOVEMBER",
	"DECEMBER",
}

local categories = {}
for _, category in ipairs(MonthlyLeaderboardConfig.CATEGORIES) do
	categories[category.Key] = category
end

local function utcOffset(time: number) -- 1 equivalent call inferred from this helper
	return os.time(os.date("!*t", time)) - time
end

local function monthStart(year: number, month: number) -- 2 equivalent calls inferred from this helper
	local time = os.time({
		year = year,
		month = month, day = 1, hour = 0, min = 0, sec = 0,
	})

	return time - utcOffset(time) -- inferred equivalent call
end

local function parsePeriod(text: string): (number?, number?) -- 3 equivalent calls inferred from this helper
	local match, match2 = string.match(text, "^(%d%d%d%d)%-(%d%d)$")
	local number = tonumber(match)
	local number2 = tonumber(match2)
	assert(number ~= nil and number2 ~= nil and number2 >= 1 and number2 <= 12, "Invalid monthly leaderboard period")
	return number, number2
end

function MonthlyLeaderboardConfig.GetCategory(key: string)
	return categories[key]
end

function MonthlyLeaderboardConfig.StoreName(a: string, b: string): string
	return ("ZSM_%s_%s"):format(a, b)
end

function MonthlyLeaderboardConfig.PeriodKey(p: number?): string
	local result = os.date("!*t", p or os.time())
	return string.format("%04d-%02d", result.year, result.month)
end

function MonthlyLeaderboardConfig.PreviousPeriodKey(text: string)
	local period, v = parsePeriod(text) -- inferred equivalent call
	return MonthlyLeaderboardConfig.PeriodKey(monthStart(period, v - 1)) -- inferred equivalent call
end

function MonthlyLeaderboardConfig.NextResetAt(text: string)
	local period, v = parsePeriod(text) -- inferred equivalent call
	return monthStart(period, v + 1) -- inferred equivalent call
end

function MonthlyLeaderboardConfig.PeriodLabel(text: string): string
	local period, key = parsePeriod(text) -- inferred equivalent call
	return string.format("%s %04d", list[key], period)
end

return MonthlyLeaderboardConfig