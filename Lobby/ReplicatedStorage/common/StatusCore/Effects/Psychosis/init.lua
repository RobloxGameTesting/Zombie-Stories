local StagedStatus = require(script.Parent.Parent.Classes.StagedStatus)
local ScreenEffect = require(script.ScreenEffect)

local Psychosis = StagedStatus.define("Psychosis", {
	require(script.Stages.FactorySettings),
	require(script.Stages.Psychosis),
	require(script.Stages.Crash),
}, { SuspendEffect = "PsychoReboot" })

function Psychosis:Snapshot()
	local current = self._current
	if current and current.Duration then
		return { Potency = current.RebootTo or 0 }
	end
	return { Potency = self.Potency }
end

function Psychosis.RefreshView(p)
	ScreenEffect.update(p)
end

return Psychosis