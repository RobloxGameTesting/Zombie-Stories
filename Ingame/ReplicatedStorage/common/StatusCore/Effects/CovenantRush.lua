local MovementModifierStatus = require(script.Parent.Parent.Classes.MovementModifierStatus)

local extended = MovementModifierStatus.extend("CovenantRush")

extended.SPEED_BONUS = 0.3

extended.DisplayName = "Covenant Grace"
extended.Icon = "rbxassetid://70952177143973"
extended.Description = "-Movement speed +30%."

extended.Color = Color3.fromRGB(120, 200, 255)
extended.DefaultPotency = 1
extended.PotencyCeiling = 1
extended.DefaultDuration = 4
extended.StackMode = "Extend"
extended.CountIsTimer = true

extended.SpeedPerPotency = extended.SPEED_BONUS
extended.MaxSpeedDelta = extended.SPEED_BONUS

return extended