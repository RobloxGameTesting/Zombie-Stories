local RunService = game:GetService("RunService")

local Clock = {}
local timeLeft = 0

function Clock.Now()
	return workspace:GetServerTimeNow() + timeLeft
end

function Clock.SetPreview(preview)
	if not RunService:IsStudio() then
		return
	end
	timeLeft = if preview == nil then 0 else preview - workspace:GetServerTimeNow()
end

return Clock