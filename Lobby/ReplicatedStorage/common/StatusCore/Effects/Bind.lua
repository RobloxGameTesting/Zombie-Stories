local MovementModifierStatus = require(script.Parent.Parent.Classes.MovementModifierStatus)

local extended = MovementModifierStatus.extend("Bind")

extended.Icon = ""
extended.Description = "Reduces player movement speed by 5% per potency, up to 90%, until the effect expires."
extended.Color = Color3.fromRGB(180, 150, 255)
extended.Tags = { Ailment = true }
extended.DefaultDuration = 3
extended.DefaultPotency = 1
extended.PotencyCeiling = 20
extended.StackMode = "Standard"

extended.SpeedPerPotency = -0.05
extended.MaxSpeedDelta = 0.9

return extended