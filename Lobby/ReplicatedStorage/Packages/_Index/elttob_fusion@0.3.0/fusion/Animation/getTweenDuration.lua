-- 2 of 2 functions are the same as in fusion 0.4.0-dev1 (dphfox/Fusion, MIT) and take their names from there

local TweenService = game:GetService("TweenService")

local function getTweenDuration(tweenInfo)
	if tweenInfo.RepeatCount <= -1 then
		return math.huge
	end
	local tweenDuration = tweenInfo.DelayTime + tweenInfo.Time
	if tweenInfo.Reverses then
		tweenDuration += tweenInfo.Time
	end
	return tweenDuration * (tweenInfo.RepeatCount + 1)
end

return getTweenDuration