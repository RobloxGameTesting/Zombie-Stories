local Red = require(game.ReplicatedStorage.Packages.Red)

return Red.SharedEvent("DoorSystem", function(data)
	if typeof(data) ~= "table" then
		return nil
	end

	local action = data.action
	local doorId = data.doorId
	local state = data.state

	if typeof(action) ~= "string" or typeof(doorId) ~= "string" then
		return nil
	end

	if action == "Proximity" then
		if typeof(state) ~= "boolean" then
			return nil
		end
	elseif action == "StopCycle" then
		if state ~= nil and typeof(state) ~= "boolean" then
			return nil
		end
	else
		return nil
	end

	return {
		action = action,
		doorId = doorId,
		state = state,
	}
end)