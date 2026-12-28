local RunService = game:GetService("RunService")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")

local function convert(child) -- 1 equivalent call inferred from this helper
	local keyframeSequence = child:FindFirstChildWhichIsA("KeyframeSequence")
	if keyframeSequence then
		child.AnimationId = KeyframeSequenceProvider:RegisterKeyframeSequence(keyframeSequence)
	end
end

return function(instance)
	for _, child in next, instance:GetChildren() do
		convert(child) -- inferred equivalent call
	end
end