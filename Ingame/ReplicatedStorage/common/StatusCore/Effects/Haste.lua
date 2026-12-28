local MovementModifierStatus = require(script.Parent.Parent.Classes.MovementModifierStatus)

local extended = MovementModifierStatus.extend("Haste")

extended.Icon = ""
extended.Description = "Each stack increases movement speed by 5% (max 100%). Expires 8s after without gaining stacks."

extended.Color = Color3.fromRGB(117, 255, 170)
extended.Family = "Haste"
extended.DefaultDuration = 8
extended.DefaultPotency = 1
extended.PotencyCeiling = 20
extended.StackMode = "Stack"

extended.SpeedPerPotency = 0.05
extended.MaxSpeedDelta = 1

return extended