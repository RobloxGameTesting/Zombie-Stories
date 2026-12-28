local TweenService = game:GetService("TweenService")

local function getTweenRatio(tweenInfo, p: number)
	local delayTime = tweenInfo.DelayTime
	local time = tweenInfo.Time
	local reverses = tweenInfo.Reverses
	local v = 1 + tweenInfo.RepeatCount
	local easingStyle = tweenInfo.EasingStyle
	local easingDirection = tweenInfo.EasingDirection

	local v2 = delayTime + time
	if reverses then
		v2 += time
	end

	if p >= v2 * v then
		return 1
	end

	local remainder = p % v2

	if delayTime >= remainder then
		return 0
	end

	local v3 = (remainder - delayTime) / time
	if v3 > 1 then
		v3 = 2 - v3
	end

	local value = TweenService:GetValue(v3, easingStyle, easingDirection)
	return value
end

return getTweenRatio