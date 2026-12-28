local BaseStatus = require(script.Parent.Parent.Classes.BaseStatus)

local extended = BaseStatus.extend("SharkCurse")

extended.DisplayName = "Shark Curse"
extended.Icon = ""
extended.Description = [[
[Blahaj-EXE]
-Lasts until you die.
-Movement speed -55% while Blahaj-EXE is not equipped.
-Travel 150 studs every 30s or be downed.]]

extended.Color = Color3.fromRGB(170, 74, 68)
extended.PotencyCeiling = 1
extended.ShowPotency = false
extended.ShowTimer = false

return extended