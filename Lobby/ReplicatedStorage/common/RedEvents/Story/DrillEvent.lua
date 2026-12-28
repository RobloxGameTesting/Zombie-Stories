local Red = require(game.ReplicatedStorage.Packages.Red)

local actionSet = {
	Enable = true,
	UpdateState = true,
	Disable = true,
}

local stateSet = {
	Broken = true,
	Fixed = true,
}

return Red.SharedEvent("Drill", function(p)
	if typeof(p) ~= "table" then
		return nil
	end

	local action = p.action
	if not actionSet[action] then
		return nil
	end

	if action == "Disable" then
		return { action = action }
	end

	local state = p.state
	if typeof(state) ~= "string" or not stateSet[state] then
		return nil
	end

	return {
		action = action,
		state = state,
	}
end)