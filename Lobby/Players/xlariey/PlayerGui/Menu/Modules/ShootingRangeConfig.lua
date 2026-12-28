local ShootingRangeConfig = {}

local defaults = {
	TopEnabled = true,
	BottomEnabled = true,
	TargetCount = 10,
}

local targetCountPresets = { 5, 10, 20 }

ShootingRangeConfig.Defaults = table.freeze(defaults)
ShootingRangeConfig.TargetCountPresets = table.freeze(targetCountPresets)

function ShootingRangeConfig.CloneDefaults()
	return {
		TopEnabled = defaults.TopEnabled,
		BottomEnabled = defaults.BottomEnabled,
		TargetCount = defaults.TargetCount,
	}
end

function ShootingRangeConfig.Sanitize(value)
	local v = value or defaults
	local targetCount = tonumber(v.TargetCount) or defaults.TargetCount

	return {
		TopEnabled = v.TopEnabled == true,
		BottomEnabled = v.BottomEnabled == true,
		TargetCount = math.max(1, math.floor(targetCount)),
	}
end

function ShootingRangeConfig.GetEnabledTargets(list, p)
	local enabledTargets = {}

	for _, enabledTarget in ipairs(list) do
		local enabled = enabledTarget.Kind == "Top" and p.TopEnabled
			or enabledTarget.Kind == "Bottom" and p.BottomEnabled
		if enabled then
			table.insert(enabledTargets, enabledTarget)
		end
	end

	return enabledTargets
end

function ShootingRangeConfig.SelectTargets(list, p, object: Random)
	local enabledTargets = ShootingRangeConfig.GetEnabledTargets(list, p)
	local clone = table.clone(enabledTargets)

	for i = #clone, 2, -1 do
		local integer = object:NextInteger(1, i)
		clone[i], clone[integer] = clone[integer], clone[i]
	end

	local count = math.min(p.TargetCount, #clone)
	local result = table.create(count)
	for i = 1, count do
		table.insert(result, clone[i])
	end

	return result, count, #enabledTargets
end

function ShootingRangeConfig.GetSetupKey(p, p2: number): string
	return string.format(
		"%s:%s:%d",
		p.TopEnabled and "top" or "no-top",
		p.BottomEnabled and "bottom" or "no-bottom",
		p2
	)
end

return ShootingRangeConfig