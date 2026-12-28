local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

return function(options)
	local scope = options.scope:innerScope()

	local fadeLowerOffset = options.fadeLowerOffset or 0.001
	local fadeUpperOffset = options.fadeUpperOffset or 0.001

	local minTransparency = options.MinTransparency or 0
	local maxTransparency = options.MaxTransparency or 1

	if options.Reversed then
		minTransparency, maxTransparency = maxTransparency, minTransparency
	end

	return scope:New("UIGradient")({
		Rotation = options.Rotation or 0,
		Transparency = scope:Computed(function(use): NumberSequence
			local currentValue = use(options.CurrentValue)
			local maxValue = use(options.MaxValue)

			local value = use(minTransparency)
			local value2 = use(maxTransparency)

			if maxValue == 0 then
				return NumberSequence.new({
					NumberSequenceKeypoint.new(0, value2),
					NumberSequenceKeypoint.new(1, value2),
				})
			end

			local clamped = math.clamp(currentValue / maxValue, 0, 1)

			return NumberSequence.new({
				NumberSequenceKeypoint.new(0, value),
				NumberSequenceKeypoint.new(math.max(clamped - fadeLowerOffset, 0), value),
				NumberSequenceKeypoint.new(math.min(clamped + fadeUpperOffset, 1), value2),
				NumberSequenceKeypoint.new(1, value2),
			})
		end),
	})
end