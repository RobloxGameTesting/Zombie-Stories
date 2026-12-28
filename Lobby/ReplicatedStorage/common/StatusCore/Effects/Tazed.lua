local MovementModifierStatus = require(script.Parent.Parent.Classes.MovementModifierStatus)

local extended = MovementModifierStatus.extend("Tazed")
extended.DisplayName = "Tazed"
extended.Icon = "rbxassetid://75797385943935"
extended.ShowPotency = false
extended.Description = "Prevents movement, jumping, firing, swapping and blocking."
extended.Color = Color3.fromRGB(125, 220, 255)
extended.Tags = { Ailment = true }
extended.DefaultDuration = 5
extended.DefaultPotency = 1
extended.PotencyCeiling = 1
extended.SpeedPerPotency = -1
extended.MaxSpeedDelta = 1
extended.WeaponBonuses = { CantFire = 1, CantSwap = 1, CantBlock = 1 }

return extended