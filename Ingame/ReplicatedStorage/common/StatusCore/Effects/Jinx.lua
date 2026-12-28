local BaseStatus = require(script.Parent.Parent.Classes.BaseStatus)

local extended = BaseStatus.extend("Jinx")

extended.DisplayName = "Jinx"
extended.Icon = ""
extended.Description = [[
[Applies to The Trickster Only]
-Max Stacks: 5
-For every stack, damage dealt to The Trickster -10%.
-Hitting The Trickster removes 1 stack.
-Expires 20s without gaining a stack.]]

extended.Color = Color3.fromRGB(170, 110, 255)
extended.Tags = { Ailment = true }
extended.DefaultDuration = 20
extended.DefaultPotency = 1
extended.PotencyCeiling = 5
extended.StackMode = "Stack"

extended.DamageStep = 0.1

return extended