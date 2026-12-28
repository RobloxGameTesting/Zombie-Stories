return {
	Name = "xmasslots",
	Group = "Debug",
	Description = "Show or hide Christmas image slot labels.",
	Args = {
		{ Type = "string", Name = "mode", Description = "Show or hide Christmas image slot labels.", Optional = false },
	},
	ClientRun = function(p, value: string?)
		local playerGui = p.Executor:FindFirstChildOfClass("PlayerGui")
		local christmasEventControl = playerGui and playerGui:FindFirstChild("ChristmasEventControl")
		if not christmasEventControl then
			return "Christmas window is only in the lobby."
		end
		value = string.lower(value or "")
		if value ~= "on" and value ~= "off" then
			return "Use xmasslots on or off."
		end
		local _, v = christmasEventControl:Invoke("Slots", value == "on")
		return v
	end,
}