local Red = require(game.ReplicatedStorage.Packages.Red)

return Red.SharedEvent("ParachuteAlarm", function(data)
	if typeof(data) ~= "table" then
		return nil
	end

	local action = data.action
	local session = data.session

	if action ~= "Start" and action ~= "Stop" or typeof(session) ~= "string" or session == "" then
		return nil
	end

	if action == "Start" then
		local config = data.config
		if config ~= nil and typeof(config) ~= "table" then
			return nil
		end

		return {
			action = action,
			session = session,
			config = config,
		}
	end

	if data.makeRed ~= nil and typeof(data.makeRed) ~= "boolean" then
		return nil
	end

	return {
		action = action,
		session = session,
		makeRed = data.makeRed,
	}
end)