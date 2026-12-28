local BaseStatus = require(script.Parent.Parent.Parent.Classes.BaseStatus)

local PsychoReboot = BaseStatus.extend("PsychoReboot")

PsychoReboot.DisplayName = "HARDWARE FAILURE [REBOOTING]"
PsychoReboot.Icon = ""
PsychoReboot.Description = [[
[Applies to Errata Only]
-Lasts 18s.
-Cannot gain stacks.
-Hardware (Psychosis) gives no bonuses.]]

PsychoReboot.Color = Color3.fromRGB(90, 90, 100)
PsychoReboot.DefaultDuration = 18
PsychoReboot.ShowPotency = false
PsychoReboot.StackMode = "Ignore"

PsychoReboot.Meter = "Psychosis"

function PsychoReboot:_pokeMeter()
	local result = rawget(self._target:GetEntity(), "__statusContainer")
	local v = result and result:Get(self.Meter)
	if v and not v._destroyed then
		v:_refresh()
	end
end

function PsychoReboot:OnApply()
	self:_pokeMeter()
end

function PsychoReboot:OnExpire()
	self:_pokeMeter()
end

return PsychoReboot