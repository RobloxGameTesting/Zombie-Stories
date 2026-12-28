local Haste = require(script.Parent.Haste)

local BladeHaste = Haste.extend("BladeHaste")

BladeHaste.Description = "X-Blade's Haste increases movement speed by 5% per potency, up to 100%. Kills grant potency and taking damage removes it; it has no countdown."

BladeHaste.ShowTimer = false
BladeHaste.ShowPotency = true
BladeHaste.HideStatus = true

function BladeHaste:_startTimer()
	self._TimeRemaining = nil
	self.Expiry = nil
end

function BladeHaste:Refresh() end

function BladeHaste:Update(p: number): boolean
	if self.Tick then
		self:Tick(p)
	end
	return false
end

return BladeHaste