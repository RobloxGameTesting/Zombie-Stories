return {
	Name = "blink",
	Aliases = { "b" },
	Description = "Teleports you to where your mouse is hovering.",
	Group = "Debug",
	Args = {},

	ClientRun = function(p): string
		local mouse = p.Executor:GetMouse()
		local character = p.Executor.Character

		if not character then
			return "You don't have a character."
		end

		local ignore = workspace:FindFirstChild("Ignore")
		if ignore then
			mouse.TargetFilter = ignore
		end

		character:MoveTo(mouse.Hit.p)

		return "Blinked!"
	end,
}