return {
	Name = "overridewalkspeed",
	Aliases = { "ws" },
	Description = "Override player walkspeed to single value.",
	Group = "Debug",
	Args = {
		{
			Type = "integer",
			Name = "walkspeed",
			Description = "The walkspeed. Negative number resets.",
		},
	},

	ClientRun = function(_, walkSpeedOverride: number): string
		local ZS_Framework = game:GetService("ReplicatedStorage").common.ZS_Framework
		local LocalPlayerController = require(ZS_Framework.Modules.Controllers.LocalPlayerController)

		if walkSpeedOverride < 0 then walkSpeedOverride = nil end

		LocalPlayerController:SetWalkSpeedOverride(walkSpeedOverride)

		if walkSpeedOverride then
			return string.format("Set override walkspeed to %d", walkSpeedOverride)
		end
		return "Reset walkspeed"
	end,
}