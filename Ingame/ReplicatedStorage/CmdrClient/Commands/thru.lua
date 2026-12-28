return {
	Name = "thru",
	Aliases = { "t", "through" },
	Description = "Teleports you through whatever your mouse is hovering over, placing you equidistantly from the wall.",
	Group = "Debug",
	Args = {
		{
			Type = "number",
			Name = "Extra distance",
			Description = "Go through the wall an additional X studs.",
			Default = 0,
		},
	},

	ClientRun = function(p, p2): string
		local mouse = p.Executor:GetMouse()
		local character = p.Executor.Character

		if not character or not character:FindFirstChild("HumanoidRootPart") then
			return "You don't have a character."
		end

		local ignore = workspace:FindFirstChild("Ignore")
		if ignore then
			mouse.TargetFilter = ignore
		end

		local position = character.HumanoidRootPart.Position
		local difference = mouse.Hit.p - position

		character:MoveTo(difference * 2 + difference.unit * p2 + position)

		return "Blinked!"
	end,
}