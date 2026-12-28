local BaseStatus = require(script.Parent.Parent.Classes.BaseStatus)

local extended = BaseStatus.extend("Dread")

extended.DisplayName = "Dread"
extended.Icon = "rbxassetid://13492316854"
extended.Description = [[
[Applies to The Cursed One Only]
-Hits from The Cursed One deal more damage.
-Hits from The Cursed One ignore your shield.
-Lifted by standing in the light.]]

extended.Color = Color3.fromRGB(90, 70, 140)
extended.Tags = { Ailment = true }
extended.StackMode = "Refresh"

return extended