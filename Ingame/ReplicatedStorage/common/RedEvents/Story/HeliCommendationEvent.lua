local Red = require(game.ReplicatedStorage.Packages.Red)

local function cleanString(value, p) -- 6 equivalent calls inferred from this helper
	if typeof(value) ~= "string" or p < #value then
		return nil
	end
	return value
end

local function cleanEntry(entry)
	if typeof(entry) ~= "table" then
		return nil
	end

	local userId = tonumber(entry.userId)
	local seatIndex = tonumber(entry.seatIndex)
	local name = cleanString(entry.name, 80) -- inferred equivalent call
	local id = cleanString(entry.id, 40) -- inferred equivalent call
	local title = cleanString(entry.title, 80) -- inferred equivalent call
	local descriptor = cleanString(entry.descriptor, 120) -- inferred equivalent call
	if
		not userId
		or userId < 0
		or userId ~= math.floor(userId)
		or not seatIndex
		or seatIndex < 1
		or seatIndex > 6
		or seatIndex ~= math.floor(seatIndex)
		or not name
		or not id
		or not title
		or not descriptor
	then
		return nil
	end

	local value = entry.value
	local valueIsNumeric = entry.valueIsNumeric == true
	local countUpDuration = tonumber(entry.countUpDuration)
	local presentationSeconds = tonumber(entry.presentationSeconds)
	local v

	if valueIsNumeric then
		value = tonumber(value)
		if not value or value ~= value or value < 0 or value >= math.huge then
			return nil
		end
		if countUpDuration and (countUpDuration < 0.1 or countUpDuration > 10) then
			return nil
		end
	else
		value = cleanString(value, 80) -- inferred equivalent call

		if not value then
			v = nil
			return v
		end
		countUpDuration = nil
	end
	if presentationSeconds and (presentationSeconds < 1 or presentationSeconds > 15) then
		return nil
	end

	v = {
		userId = userId,
		name = name,
		seatIndex = seatIndex,
		id = id,
		title = title,
		descriptor = descriptor,
		value = value,
		valueIsNumeric = valueIsNumeric,
		isSuperlative = entry.isSuperlative == true,
		countUpDuration = countUpDuration,
		presentationSeconds = presentationSeconds,
	}

	return v
end

return Red.SharedEvent("HeliCommendation", function(data)
	if typeof(data) ~= "table" then
		return nil
	end

	local action = data.action
	if action == "Stop" then
		return { action = action }
	end
	if action ~= "Start" or typeof(data.entries) ~= "table" then
		return nil
	end

	local secondsPerPlayer = tonumber(data.secondsPerPlayer)
	local outcome = cleanString(data.outcome, 20) -- inferred equivalent call
	if not secondsPerPlayer or secondsPerPlayer < 1 or secondsPerPlayer > 15 or not outcome then
		return nil
	end

	local entries = {}
	for i, entry in ipairs(data.entries) do
		if i > 6 then
			return nil
		end
		local entry2 = cleanEntry(entry)
		if not entry2 then
			return nil
		end
		table.insert(entries, entry2)
	end
	if #entries == 0 then
		return nil
	end

	return {
		action = action,
		entries = entries,
		secondsPerPlayer = secondsPerPlayer,
		outcome = outcome,
	}
end)