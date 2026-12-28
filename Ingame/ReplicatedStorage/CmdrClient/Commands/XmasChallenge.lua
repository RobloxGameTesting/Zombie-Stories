return {
	Name = "xmaschallenge",
	Description = "Edit a Christmas challenge or stage the Challenges tab in a Studio lobby.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "id", Description = "Christmas challenge ID, or all for reset or stage" },
		{ Type = "string", Name = "action", Description = "complete, claim, reset, progress or stage" },
		{ Type = "integer", Name = "count", Optional = true, Description = "Progress count" },
	},
	ClientRun = function(p, kind: string, kind2: string)
		if kind == "all" and kind2 == "stage" then
			if not game:GetService("RunService"):IsStudio() or game.GameId ~= 0 then
				return "Local Studio test build required."
			end
			local playerGui = p.Executor:FindFirstChildOfClass("PlayerGui")
			local christmasEventControl = playerGui and playerGui:FindFirstChild("ChristmasEventControl")
			if not christmasEventControl then
				return "Christmas window is only in the lobby."
			end
			christmasEventControl:Invoke("Open", "challenges")
		end
	end,
}