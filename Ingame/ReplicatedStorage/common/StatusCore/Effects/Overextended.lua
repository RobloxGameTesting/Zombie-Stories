local MovementModifierStatus = require(script.Parent.Parent.Classes.MovementModifierStatus)

local extended = MovementModifierStatus.extend("Overextended")

extended.DisplayName = "Overextended"
extended.Icon = "rbxassetid://114587255288007"
extended.Description = "-Movement Speed -40%."

extended.Color = Color3.fromRGB(255, 120, 120)
extended.Tags = { Ailment = true }
extended.DefaultDuration = 3
extended.DefaultPotency = 1
extended.PotencyCeiling = 1
extended.StackMode = "Standard"

extended.SpeedPerPotency = -0.4
extended.MaxSpeedDelta = 0.4

return extended