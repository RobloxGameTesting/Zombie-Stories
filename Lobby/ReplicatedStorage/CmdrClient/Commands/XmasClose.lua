return {
	Name = "xmasclose",
	Group = "Debug",
	Description = "Close the Christmas window and end its preview.",
	Args = {},
	ClientRun = function(p)
		local playerGui = p.Executor:FindFirstChildOfClass("PlayerGui")
		local christmasEventControl = playerGui and playerGui:FindFirstChild("ChristmasEventControl")
		if not christmasEventControl then
			return "Christmas window is only in the lobby."
		end
		local _, v = christmasEventControl:Invoke("Close")
		return v
	end,
}