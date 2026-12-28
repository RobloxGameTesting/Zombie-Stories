local BaseStatus = require(script.Parent.Parent.Classes.BaseStatus)

local Overstrain = BaseStatus.extend("Overstrain")

Overstrain.STAMINA_COST_PER_STACK = 0.2
Overstrain.STAMINA_PER_STACK = 8

Overstrain.DisplayName = "Overstrain"
Overstrain.Icon = "rbxassetid://72844126243370"
Overstrain.Description = "-Max Stacks: 5\n-Stamina cost +20% per stack (max +100%).\n-Lasts 10s; gaining a stack (including max stacks) resets the timer.\n"

Overstrain.Color = Color3.fromRGB(120, 255, 255)
Overstrain.DefaultPotency = 1
Overstrain.PotencyCeiling = 5
Overstrain.DefaultDuration = 10
Overstrain.StackMode = "Stack"

function Overstrain.staminaCostMult(x: number)
	return 1 + x * Overstrain.STAMINA_COST_PER_STACK
end

return Overstrain