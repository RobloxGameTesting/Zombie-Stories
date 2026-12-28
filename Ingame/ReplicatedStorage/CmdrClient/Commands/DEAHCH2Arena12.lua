return {
	Name = "deahch2arena12",
	Description = "Golden Hour Arena 12 staging and diagnostics (Debug permissions)",
	Group = "Debug",
	Data = function(_, kind: string, kind2: string)
		if
			game:GetService("RunService"):IsStudio()
			and kind == "measure"
			and kind2 == "view"
			and workspace.CurrentCamera
		then
			return workspace.CurrentCamera.CFrame
		end
	end,
	ClientRun = function(p, kind: string, p2)
		if not game:GetService("RunService"):IsStudio() then
			return
		end
		local chapter = game.ReplicatedStorage:FindFirstChild("chapter")
		local modules = chapter and chapter:FindFirstChild("Modules")
		local arena12StudioReadout = modules and modules:FindFirstChild("Arena12StudioReadout")
		if arena12StudioReadout and kind == "stance" then
			require(arena12StudioReadout).stance(p, p2)
		elseif arena12StudioReadout and kind == "measure" then
			task.spawn(function()
				require(arena12StudioReadout).client(p, p2)
			end)
		end
	end,
	Args = {
		{
			Type = "string",
			Name = "action",
			Description = "start | status | reset | skip | isolate | hits | waves | escort | release | nextwave | sim | measure | stand | stance",
			Optional = true,
			Default = "start",
		},
		{
			Type = "string",
			Name = "arg",
			Description = "Phase, enemy, escort leg 1-14 or lockout, on/off, clear, fall/reset/leave/rejoin, view/markers/mirror/beamer/prompt, stance prone/status",
			Optional = true,
		},
		{
			Type = "string",
			Name = "mode",
			Description = "isolate: fresh or replacement",
			Optional = true,
		},
	},
}