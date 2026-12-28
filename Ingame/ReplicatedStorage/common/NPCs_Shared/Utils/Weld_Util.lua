local function WeldTogether(part0, part1, className, parent, flag) -- 1 equivalent call inferred from this helper
	local instance = Instance.new(className)
	instance.Name = part0.Name .. ":" .. part1.Name
	instance.Part0 = part0
	instance.Part1 = part1

	if not flag then
		instance.C0 = instance.Part0.CFrame:Inverse() * instance.Part1.CFrame
	end
	instance.Parent = parent or part0

	return instance
end

local function WeldAllToBase(instance, p, p2)
	local partSet = {}
	local function addTo(part) -- 2 equivalent calls inferred from this helper
		if not partSet[part] and part ~= p then
			part.Anchored = false
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			partSet[part] = true
		end
	end
	for _, part in pairs(instance:GetChildren()) do
		if part:IsA("BasePart") then
			addTo(part) -- inferred equivalent call
		end
		for _, part2 in pairs(part:GetDescendants()) do
			if part2:IsA("BasePart") and not partSet[part2] then
				addTo(part2) -- inferred equivalent call
			end
		end
	end
	for k, _ in pairs(partSet) do
		WeldTogether(p, k, "Weld", p, p2) -- inferred equivalent call
	end
end

return { WeldTogether, WeldAllToBase }