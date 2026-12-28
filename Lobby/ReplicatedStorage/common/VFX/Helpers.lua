local Players = game:GetService("Players")

local Helpers = {}

local childNames = { "Ignore", "Zombies" }

function Helpers.EmitAll(instance)
	for _, emitter in instance:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end
		local emitCount = emitter:GetAttribute("EmitCount") or 1
		task.delay(emitter:GetAttribute("EmitDelay") or 0, function()
			if emitter.Parent then
				emitter:Emit(emitCount)
			end
		end)
	end
end

function Helpers.Tint(instance, color: Color3)
	for _, descendant in instance:GetDescendants() do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") then
			descendant.Color = ColorSequence.new(color)
		elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
			descendant.Color3 = color
		elseif descendant:IsA("ImageLabel") then
			descendant.ImageColor3 = color
		elseif descendant:IsA("Light") then
			descendant.Color = color
		end
	end
end

function Helpers.GetLifetime(instance)
	local maxValue = 0
	for _, emitter in instance:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			maxValue = math.max(maxValue, (emitter:GetAttribute("EmitDelay") or 0) + emitter.Lifetime.Max)
		end
	end
	return maxValue
end

function Helpers.SnapToGround(cframe: CFrame): CFrame
	local filterDescendantsInstances = {}
	for _, childName in childNames do
		table.insert(filterDescendantsInstances, workspace:FindFirstChild(childName))
	end
	for _, player in Players:GetPlayers() do
		table.insert(filterDescendantsInstances, player.Character)
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	raycastParams.IgnoreWater = true

	local origin = cframe.Position + Vector3.new(0, 3, 0)
	local raycastResult = workspace:Raycast(origin, Vector3.new(0, -63, 0), raycastParams)
	if not raycastResult then
		return cframe
	end
	local _, ry = cframe:ToOrientation()
	return CFrame.new(raycastResult.Position) * CFrame.Angles(0, ry, 0)
end

return Helpers