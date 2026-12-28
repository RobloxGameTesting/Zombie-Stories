local MovementModifierStatus = require(script.Parent.Parent.Classes.MovementModifierStatus)

local extended = MovementModifierStatus.extend("SharkSurge")

extended.DisplayName = "Shark Surge"
extended.Icon = ""
extended.Description = [[
[Blahaj-EXE]
-Movement speed +55%.
-Lasts 12s.]]

extended.Color = Color3.fromRGB(102, 255, 0)
extended.DefaultDuration = 12
extended.DefaultPotency = 1
extended.PotencyCeiling = 1
extended.StackMode = "Refresh"

extended.SpeedPerPotency = 0.55
extended.MaxSpeedDelta = 0.55

return extended