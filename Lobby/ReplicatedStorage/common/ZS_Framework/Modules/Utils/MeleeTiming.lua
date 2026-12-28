local MeleeTiming = {}

function MeleeTiming.GetSwingWindow(data, flag: boolean, value: string?, value2: number?)
	local start = flag and data.HeavySwingStart or data.SwingStart or 0
	local swingEnd = flag and data.HeavySwingEnd or data.SwingEnd or 0
	local delayPerShot = flag and data.HeavyDelayPerShot or data.DelayPerShot

	local sum = start + swingEnd
	local v
	if sum > 0 then
		v = ((delayPerShot == nil or delayPerShot == 0) and 1 or delayPerShot) / sum
	else
		v = 1
	end

	if data.SwingData then
		local swing1 = data.SwingData[value or "Swing1"] or data.SwingData.Swing1
		if swing1 and swing1.start then
			start = swing1.start
		end
	end

	local swingRPMScaling = if flag then data.HeavySwingRPMScaling else data.SwingRPMScaling
	if swingRPMScaling then
		start *= v
		swingEnd *= v
	end

	local v2 = value2 or 1
	return start / v2, swingEnd / v2, v
end

function MeleeTiming.GetAnimationScale(p, flag: boolean, value: number?)
	local swingAnimationTimeScale = if flag then p.HeavySwingAnimationTimeScale else p.SwingAnimationTimeScale
	return (swingAnimationTimeScale or 1) * (value or 1)
end

return MeleeTiming