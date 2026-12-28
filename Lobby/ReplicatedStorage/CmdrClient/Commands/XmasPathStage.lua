return {
	Name = "xmaspathstage",
	Description = "Open the Christmas reward path and stage ownership and balances in the local test lobby.",
	Group = "Debug",
	Args = {
		{ Type = "string", Name = "preset", Description = "Node ID, empty, mid or max" },
		{ Type = "integer", Name = "snowflakes", Description = "Snowflake balance", Default = 420 },
		{ Type = "integer", Name = "zbucks", Description = "Z$ balance", Default = 2350 },
	},
	ClientRun = function(p)
		if not game:GetService("RunService"):IsStudio() or game.GameId ~= 0 then
			return "Path staging requires a local test lobby."
		end
		local playerGui = p.Executor:FindFirstChildOfClass("PlayerGui")
		local christmasEventControl = playerGui and playerGui:FindFirstChild("ChristmasEventControl")
		if christmasEventControl then
			christmasEventControl:Invoke("Open", "path")
		end
	end,
}