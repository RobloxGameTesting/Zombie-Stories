local Red = require(game.ReplicatedStorage.Packages.Red)

return Red.SharedEvent("EscapePart2Cutscene", function(data)
	if typeof(data) ~= "table" then
		return nil
	end

	local action = data.action

	if action == "Play" then
		local cameraCFrame = data.cameraCFrame
		local travelTime = data.travelTime
		local holdTime = data.holdTime

		if cameraCFrame ~= nil and typeof(cameraCFrame) ~= "CFrame" then
			return nil
		end
		if travelTime ~= nil and typeof(travelTime) ~= "number" then
			return nil
		end
		if holdTime ~= nil and typeof(holdTime) ~= "number" then
			return nil
		end

		return {
			action = action,
			cameraCFrame = cameraCFrame,
			travelTime = travelTime,
			holdTime = holdTime,
		}
	elseif action == "StartEndCutscene" then
		local triggeringPlayerName
		if typeof(data.triggeringPlayerName) == "string" then
			triggeringPlayerName = string.sub(data.triggeringPlayerName, 1, 32)
		end
		local animations
		if typeof(data.animations) == "table" then
			animations = {}
			for k, animation in pairs(data.animations) do
				if typeof(k) == "string" and typeof(animation) == "table" then
					local id = animation.id
					if typeof(id) == "string" then
						animations[k] = {
							id = id,
							looped = animation.looped == true,
						}
					end
				end
			end
		end

		local rotorSoundId
		if typeof(data.rotorSoundId) == "string" then
			rotorSoundId = data.rotorSoundId
		end

		return {
			action = action,
			triggeringPlayerName = triggeringPlayerName,
			animations = animations,
			rotorSoundId = rotorSoundId,
		}
	elseif action == "Stop" then
		return { action = action }
	elseif action == "CompleteEndCutscene" then
		return { action = action }
	end

	return nil
end)