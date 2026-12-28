local Red = require(game.ReplicatedStorage.Packages.Red)

local function isFiniteNumber(value): boolean -- 7 equivalent calls inferred from this helper
	return typeof(value) == "number" and value == value and math.abs(value) < math.huge
end

local function boundedString(value, p: number) -- 20 equivalent calls inferred from this helper
	if typeof(value) ~= "string" or value == "" or p < #value then
		return nil
	end
	return value
end

return Red.SharedEvent("LiveEvent", function(data)
	if typeof(data) ~= "table" then
		return nil
	end
	local action = boundedString(data.action, 16) -- inferred equivalent call
	if action == "PrepareFailed" or action == "RewardShown" then
		local sessionId = boundedString(data.sessionId, 64) -- inferred equivalent call
		return sessionId and { action = action, sessionId = sessionId } or nil
	elseif action == "Ready" then
		local sessionId = boundedString(data.sessionId, 64) -- inferred equivalent call
		return sessionId and { action = action, sessionId = sessionId } or nil
	elseif action == "Complete" then
		local sessionId = boundedString(data.sessionId, 64) -- inferred equivalent call
		if not sessionId then
			return nil
		end
		local rewardText = data.rewardText and boundedString(data.rewardText, 64) or nil -- inferred equivalent call
		local returnAt = isFiniteNumber(data.returnAt) and data.returnAt or nil -- inferred equivalent call
		return {
			action = action,
			sessionId = sessionId,
			rewardText = rewardText,
			returnAt = returnAt,
		}
	elseif action == "ReturnCountdown" then
		local sessionId = boundedString(data.sessionId, 64) -- inferred equivalent call
		if not sessionId or not isFiniteNumber(data.returnAt) then -- inferred equivalent call
			return nil
		end
		return { action = action, sessionId = sessionId, returnAt = data.returnAt }
	elseif action == "Join" then
		local showingId = boundedString(data.showingId, 64) -- inferred equivalent call
		return showingId and { action = action, showingId = showingId } or nil
	elseif action == "JoinResult" then
		local showingId = boundedString(data.showingId, 64) -- inferred equivalent call
		local status = data.status
		if status ~= "Accepted" and status ~= "Retry" and status ~= "Unavailable" and status ~= "Expired" then
			return nil
		end
		return showingId and { action = action, showingId = showingId, status = status } or nil
	elseif action == "HoldCheck" then
		return { action = action }
	elseif action == "Hold" then
		local showingId = boundedString(data.showingId, 64) -- inferred equivalent call
		return showingId and { action = action, showingId = showingId } or nil
	elseif action == "HoldRelease" then
		local reason = boundedString(data.reason, 128) -- inferred equivalent call
		return reason and { action = action, reason = reason } or nil
	elseif action == "Start" then
		local sessionId = boundedString(data.sessionId, 64) -- inferred equivalent call
		if not sessionId or not isFiniteNumber(data.startAt) then -- inferred equivalent call
			return nil
		end
		return { action = action, sessionId = sessionId, startAt = data.startAt }
	elseif action == "Abort" then
		local sessionId = boundedString(data.sessionId, 64) -- inferred equivalent call
		local reason = boundedString(data.reason, 128) -- inferred equivalent call
		return sessionId and reason and { action = action, sessionId = sessionId, reason = reason } or nil
	elseif action == "Invite" then
		local eventId = boundedString(data.eventId, 48) -- inferred equivalent call
		local showingId = boundedString(data.showingId, 64) -- inferred equivalent call
		local showingKind = boundedString(data.showingKind, 16) -- inferred equivalent call
		if
			not (
				eventId
				and showingId
				and showingKind
				and isFiniteNumber(data.showAt) -- inferred equivalent call
				and isFiniteNumber(data.entryClosesAt) -- inferred equivalent call
			)
		then
			return nil
		end
		return {
			action = action,
			eventId = eventId,
			showingId = showingId,
			showAt = data.showAt,
			entryClosesAt = data.entryClosesAt,
			showingKind = showingKind,
			rewatch = data.rewatch == true,
		}
	elseif action == "InviteCancelled" then
		return { action = action }
	elseif action == "State" then
		local eventId = boundedString(data.eventId, 48) -- inferred equivalent call
		local showingId = boundedString(data.showingId, 64) -- inferred equivalent call
		local sessionId = boundedString(data.sessionId, 64) -- inferred equivalent call
		local phase = boundedString(data.phase, 16) -- inferred equivalent call
		if
			not (
				eventId
				and showingId
				and sessionId
				and phase
				and isFiniteNumber(data.showAt) -- inferred equivalent call
				and isFiniteNumber(data.cutsceneLength) -- inferred equivalent call
			)
		then
			return nil
		end
		return {
			action = action,
			eventId = eventId,
			showingId = showingId,
			sessionId = sessionId,
			showAt = data.showAt,
			phase = phase,
			cutsceneLength = math.max(0, data.cutsceneLength),
		}
	end

	return nil
end)