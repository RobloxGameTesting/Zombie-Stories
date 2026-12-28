return {
	Name = "xmaspathfocus",
	Group = "Debug",
	Description = "Focus a Christmas reward path tile, or clear the selection.",
	Args = {
		{
			Type = "string",
			Name = "node",
			Description = "Focus a Christmas reward path tile, or clear the selection.",
			Optional = true,
		},
	},
	ClientRun = function(p, p2)
		if not game:GetService("RunService"):IsStudio() then
			return "Path focus requires Studio."
		end
		local playerGui = p.Executor:FindFirstChildOfClass("PlayerGui")
		local christmasEventControl = playerGui and playerGui:FindFirstChild("ChristmasEventControl")
		if not christmasEventControl then
			return "Christmas window is only in the lobby."
		end
		local _, v = christmasEventControl:Invoke("Focus", p2)
		return v
	end,
}