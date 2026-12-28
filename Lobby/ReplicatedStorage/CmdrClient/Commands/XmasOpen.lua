return {
	Name = "xmasopen",
	Group = "Debug",
	Description = "Preview the Christmas window on roll, naughty, challenges or bundles.",
	Args = {
		{
			Type = "string",
			Name = "tab",
			Description = "Preview the Christmas window on roll, naughty, challenges or bundles.",
			Optional = true,
		},
	},
	ClientRun = function(p, p2)
		local playerGui = p.Executor:FindFirstChildOfClass("PlayerGui")
		local christmasEventControl = playerGui and playerGui:FindFirstChild("ChristmasEventControl")
		if not christmasEventControl then
			return "Christmas window is only in the lobby."
		end
		local _, v = christmasEventControl:Invoke("Open", p2)
		return v
	end,
}