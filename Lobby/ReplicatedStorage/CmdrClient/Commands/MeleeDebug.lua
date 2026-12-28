return {
	Name = "meleedebug",
	Description = "Toggle melee hitbox traces on this client.",
	Group = "Debug",
	Args = {
		{ Type = "onOff", Name = "toggle", Description = "On or off." },
	},
	ClientRun = function(_, kind: string)
		if not game:GetService("RunService"):IsStudio() then
			return "Studio only"
		end
		workspace:SetAttribute("DebugMelee", if kind == "on" then true else nil)
		return "Melee traces " .. kind
	end,
}