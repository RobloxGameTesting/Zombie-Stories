local DamageBankStatus = require(script.Parent.Parent.Classes.DamageBankStatus)

local extended = DamageBankStatus.extend("RupturedMoratorium")

extended.DisplayName = "Ruptured Moratorium"
extended.Icon = ""
extended.Description = "- All weapons deal 20% less direct damage.\n- Store all damage reduced through this effect."

extended.Color = Color3.fromRGB(150, 90, 255)
extended.Tax = 0.2

return extended