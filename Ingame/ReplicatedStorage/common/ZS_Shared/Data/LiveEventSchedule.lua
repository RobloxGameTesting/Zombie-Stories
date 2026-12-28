local LiveEventSchedule = {
	EventId = "LIVEEVENT_S1",
	ActiveFrom = 0,
	ActiveUntil = 0,
	DailyShowingsUTC = { "09:00", "21:00" },
	PreShowLeadSeconds = 1800,
	SynchronizedEntryCloseLeadSeconds = 300,
	LateCatchupSeconds = 1800,
	ReplayPreShowLeadSeconds = 1800,
	ReplayEntryCutoffSeconds = 900,
	WindowGraceSeconds = 30,
	CutsceneLength = 395.9133333333333,
}

local function parseUtcTime(text: string): number? -- 2 equivalent calls inferred from this helper
	local match, match2 = string.match(text, "^(%d%d):(%d%d)$")
	local number = tonumber(match)
	local number2 = tonumber(match2)
	if not number or not number2 or number > 23 or number2 > 59 then
		return nil
	end
	return number * 3600 + number2 * 60
end

local function isConfigured(): boolean -- 3 equivalent calls inferred from this helper
	return LiveEventSchedule.ActiveFrom > 0 and LiveEventSchedule.ActiveUntil > LiveEventSchedule.ActiveFrom
end

local function makeShowing(showAt: number, p: number, showingKind: string, entryOpenAt: number, entryClosesAt: number)
	local phase
	local immediatePlayback = false

	if showingKind == "Premiere" then
		local difference = showAt - LiveEventSchedule.SynchronizedEntryCloseLeadSeconds
		if difference > p then
			phase = "Holding"
		elseif showAt > p then
			phase = "FinalLoading"
		else
			phase = "Catchup"
			immediatePlayback = true
		end
	elseif showAt > p then
		phase = "Holding"
	else
		phase = "Catchup"
		immediatePlayback = true
	end

	return {
		eventId = LiveEventSchedule.EventId,
		showingId = string.format("%s:%s:%d", LiveEventSchedule.EventId, string.lower(showingKind), showAt),
		showingKind = showingKind,
		showAt = showAt,
		entryOpenAt = entryOpenAt,
		phase = phase,
		canEnter = p >= entryOpenAt and p <= entryClosesAt,
		immediatePlayback = immediatePlayback,
		entryClosesAt = entryClosesAt,
		windowEndsAt = entryClosesAt
			+ math.ceil(LiveEventSchedule.CutsceneLength)
			+ LiveEventSchedule.WindowGraceSeconds,
	}
end

function LiveEventSchedule.GetShowingForStartTime(value: number, p: number?, flag: boolean?, value2: number?)
	if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge or value <= 0 then
		return nil
	end

	p = math.floor(p or os.time())
	value = math.floor(value)
	local v
	if type(value2) == "number" and value2 > 0 then
		v = math.floor(value2)
	else
		v = value - LiveEventSchedule.PreShowLeadSeconds
	end
	local entryClosesAt = value + LiveEventSchedule.LateCatchupSeconds
	if p > entryClosesAt or not flag and p < v then
		return nil
	end
	return makeShowing(value, p, "Premiere", if flag then p else v, entryClosesAt)
end

local function getDailyShowing(p: number, p2: number, p3: number?)
	local difference = p - p % 86400
	for i = -1, 0 do
		local sum = difference + i * 86400
		for _, text in ipairs(LiveEventSchedule.DailyShowingsUTC) do
			local utcTime = parseUtcTime(text) -- inferred equivalent call
			if utcTime then
				local showAt = sum + utcTime
				local entryOpenAt = showAt - LiveEventSchedule.ReplayPreShowLeadSeconds
				local entryClosesAt = showAt + LiveEventSchedule.ReplayEntryCutoffSeconds
				if entryOpenAt <= p and entryClosesAt >= p and showAt >= p2 and (not p3 or showAt <= p3) then
					return makeShowing(showAt, p, "Replay", entryOpenAt, entryClosesAt)
				end
			end
		end
	end

	return nil
end

function LiveEventSchedule.GetCurrentReplayShowing(value: number, p: number?)
	if type(value) ~= "number" or value <= 0 then
		return nil
	end
	p = math.floor(p or os.time())
	local v = math.floor(value) + LiveEventSchedule.LateCatchupSeconds + 1
	if p < v then
		return nil
	end
	return getDailyShowing(p, v, nil)
end

function LiveEventSchedule.IsConfigured()
	return isConfigured() -- inferred equivalent call
end

function LiveEventSchedule.GetCurrentShowing(p: number?)
	if not isConfigured() then -- inferred equivalent call
		return nil
	end

	p = math.floor(p or os.time())
	return getDailyShowing(p, LiveEventSchedule.ActiveFrom, LiveEventSchedule.ActiveUntil)
end

function LiveEventSchedule.GetNextShowing(p: number?)
	if not isConfigured() then -- inferred equivalent call
		return nil
	end

	p = math.floor(p or os.time())
	local max = math.max(p + 1, LiveEventSchedule.ActiveFrom)
	local difference = max - max % 86400
	for i = 0, 2 do
		local sum = difference + i * 86400
		for _, text in ipairs(LiveEventSchedule.DailyShowingsUTC) do
			local utcTime = parseUtcTime(text) -- inferred equivalent call
			local showAt = utcTime and sum + utcTime
			if
				showAt
				and showAt > p
				and showAt >= LiveEventSchedule.ActiveFrom
				and showAt <= LiveEventSchedule.ActiveUntil
			then
				local entryOpenAt = showAt - LiveEventSchedule.ReplayPreShowLeadSeconds
				local entryClosesAt = showAt + LiveEventSchedule.ReplayEntryCutoffSeconds
				return makeShowing(showAt, p, "Replay", entryOpenAt, entryClosesAt)
			end
		end
	end
	return nil
end

return table.freeze(LiveEventSchedule)