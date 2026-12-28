local BaseStatus = require(script.Parent.Parent.Classes.BaseStatus)

local Fortified = BaseStatus.extend("Fortified")

Fortified.DisplayName = "Fortified"
Fortified.Icon = "rbxassetid://9021480848"
Fortified.Description = "Takes less damage while its clones are alive."
Fortified.Color = Color3.fromRGB(143, 231, 255)
Fortified.DefaultDuration = 0
Fortified.DefaultPotency = 50
Fortified.PotencyCeiling = 100
Fortified.ShowPotency = false
Fortified.BarValueFormat = "-%d%%"
Fortified.BarValueColor = Fortified.Color

function Fortified:StackMode(mode): boolean
	local potency = mode.Potency
	if potency == nil or potency == self.Potency then
		return false
	end
	self.Potency = potency
	return true
end

return Fortified