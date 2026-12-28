return {
	Name = "lobbyperf",
	Group = "Debug",
	Description = "Inspect or stage lobby rendering on your client.",
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "status, travel <node>, metrics [reset], crowd, tier, fps, shadows, effects, reset",
		},
		{ Type = "string", Name = "value", Optional = true, Description = "Count, mode, or tier" },
		{ Type = "string", Name = "set", Optional = true, Description = "mixed, stock, or heavy" },
	},
	ClientRun = function(p, p2, p3, p4)
		local PermissionsHandler = require(game:GetService("ReplicatedStorage").common.CmdrShared.PermissionsHandler)
		if not PermissionsHandler:CanRun(p.Executor, "lobbyperf") then
			return "You don't have permission to run this command."
		end
		if workspace:GetAttribute("PlaceType") ~= "Lobby" then
			return "lobbyperf only runs in the lobby."
		end
		return require(p.Executor.PlayerScripts.place.LobbyPerf).Run(p2, p3, p4)
	end,
}