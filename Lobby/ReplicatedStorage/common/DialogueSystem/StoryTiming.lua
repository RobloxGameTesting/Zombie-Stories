local StoryTiming = {}
function StoryTiming.duration(text, p): number
	local _, count = text:gsub("[,.!?]", "")
	return math.max(#text * 0.05 + count * 0.2, if p then p.Duration else 0)
end

function StoryTiming.clip(data)
	if not data or data.AssetId <= 0 or data.Duration <= 0 then
		return nil
	end
	return {
		AssetId = data.AssetId,
		Offset = data.Offset or 0,
		Duration = data.Duration,
		Marks = data.Marks,
	}
end

function StoryTiming.sequence(list, key: number, callback)
	local item = list[key]
	local v = item[6] or callback(item[1], item[2])
	if v and v.Upcoming then
		return v
	end
	local upcoming = {}
	for i = key + 1, math.min(key + 2, #list) do
		local item2 = list[i]
		local v2 = item2[6] or callback(item2[1], item2[2])
		if v2 and v2.Voice then
			table.insert(upcoming, v2.Voice)
		end
	end
	if not v and #upcoming == 0 then
		return nil
	end
	local clone = table.clone(v or {})
	clone.Upcoming = upcoming
	return clone
end

function StoryTiming.film(p, callback)
	local state = { Cues = {}, Duration = 0 }
	for _, cue in p.Cues do
		local clone = table.clone(cue)
		clone.At = state.Duration
		if clone.Text then
			clone.Dialogue = callback(clone.Text, clone.Speaker)
			local voice = clone.Dialogue and clone.Dialogue.Voice
			if voice then
				clone.Reveal = if clone.Cut then voice.Duration else math.max(clone.Reveal, voice.Duration)
				if clone.Cut then
					clone.Duration = clone.Lead + clone.Reveal + 0.2
				else
					clone.Duration = math.max(clone.Duration, clone.Lead + clone.Reveal + 0.3)
				end
			end
		end
		state.Duration += clone.Duration
		table.insert(state.Cues, clone)
	end

	for _, scoreWindow in p.ScoreWindows or {} do
		local v, sum = 0, 0
		local flag = false
		local dict = {}
		for k, cue in state.Cues do
			if flag and cue.Id == scoreWindow.EndCue then
				v += cue.At - p.Cues[k].At
				break
			elseif cue.Id == scoreWindow.StartCue then
				flag = true
				v = p.Cues[k].At - cue.At
			end
			local hold = flag and scoreWindow.Holds[cue.Id]
			if hold then
				dict[k] = math.max(0, cue.Duration - cue.Lead - cue.Reveal - hold)
				sum += dict[k]
			end
		end
		if sum > 0 and v > 0 then
			state.Duration = 0
			for k, cue in state.Cues do
				cue.At = state.Duration
				cue.Duration -= (dict[k] or 0) * math.min(1, v / sum)
				state.Duration += cue.Duration
			end
		end
	end
	local upcoming = {}
	for i = #state.Cues, 1, -1 do
		local cue = state.Cues[i]

		if #upcoming > 0 then
			cue.Upcoming = table.clone(upcoming)
		end
		if cue.Dialogue and cue.Dialogue.Voice then
			table.insert(upcoming, 1, cue.Dialogue.Voice)
			upcoming[3] = nil
		end
	end
	return state
end
return table.freeze(StoryTiming)