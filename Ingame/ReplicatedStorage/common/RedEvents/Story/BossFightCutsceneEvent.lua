local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Red = require(ReplicatedStorage.Packages.Red)

return Red.SharedEvent("BossFightCutscene", function(data)
	if typeof(data) ~= "table" then
		return nil
	end

	local action = data.action
	if typeof(action) ~= "string" then
		return nil
	end

	if action == "StartIntro" then
		local sequences = data.sequences
		if typeof(sequences) ~= "table" then
			return nil
		end

		local sequences2 = {}
		for i, sequence in ipairs(sequences) do
			if typeof(sequence) ~= "table" then
				return nil
			end

			local duration = sequence.duration
			if typeof(duration) ~= "number" or duration <= 0 then
				return nil
			end

			local easing = sequence.easing
			if easing ~= nil then
				if typeof(easing) ~= "table" then
					return nil
				end

				local style = easing.style
				local direction = easing.direction

				if style ~= nil and typeof(style) ~= "EnumItem" then
					return nil
				end

				if direction ~= nil and typeof(direction) ~= "EnumItem" then
					return nil
				end

				sequences2[i] = {
					duration = duration,
					easing = {
						style = style,
						direction = direction,
					},
				}
			else
				sequences2[i] = { duration = duration }
			end
		end

		local cutsceneMode = data.cutsceneMode
		if cutsceneMode ~= nil and typeof(cutsceneMode) ~= "string" then
			cutsceneMode = nil
		end

		return {
			action = action,
			sequences = sequences2,
			cutsceneMode = cutsceneMode,
		}
	elseif action == "BossReachedWaypoint" then
		local index = data.index
		if typeof(index) ~= "number" then
			return nil
		end

		index = math.floor(index)
		return {
			action = action,
			index = index,
		}
	elseif action == "TriggerFlash" then
		local position = data.position
		if typeof(position) ~= "Vector3" then
			return nil
		end

		local fadeIn = data.fadeIn
		if typeof(fadeIn) ~= "number" or fadeIn < 0 then
			fadeIn = 0.35
		end

		local hold = data.hold
		if typeof(hold) ~= "number" or hold < 0 then
			hold = 0.4
		end

		local fadeOut = data.fadeOut
		if typeof(fadeOut) ~= "number" or fadeOut < 0 then
			fadeOut = 0.6
		end

		return {
			action = action,
			position = position,
			fadeIn = fadeIn,
			hold = hold,
			fadeOut = fadeOut,
		}
	elseif action == "EndFlash" then
		return { action = action }
	elseif action == "BossSpawned" then
		return { action = action }
	elseif action == "EndCutscene" then
		return { action = action }
	end

	return nil
end)