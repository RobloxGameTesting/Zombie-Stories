local CollectionService = game:GetService("CollectionService")

local OutfitVFX = {}

local object = setmetatable({}, { __mode = "k" })

function OutfitVFX.VfxTagFor(player)
	local v = if typeof(player) == "Instance" then player.Name else tostring(player)
	return v .. "_OutfitVFX"
end

local function track(key, p) -- 2 equivalent calls inferred from this helper
	local list = object[key]
	if not list then
		list = {}
		object[key] = list
	end
	table.insert(list, p)
end

function OutfitVFX.Cleanup(ancestor, p)
	local instances = object[ancestor]
	if instances then
		for _, instance in ipairs(instances) do
			if instance.Parent then
				instance:Destroy()
			end
		end
		object[ancestor] = nil
	end

	local player = p and p.Player
	if player then
		for _, instance in ipairs(CollectionService:GetTagged(OutfitVFX.VfxTagFor(player))) do
			if instance:IsDescendantOf(ancestor) then
				instance:Destroy()
			end
		end
	end
end

function OutfitVFX.Apply(instance, instance2, p)
	local humanoidRootPart = instance2 and instance2:FindFirstChild("HumanoidRootPart")
	local humanoidRootPart2 = instance:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart or not humanoidRootPart2 or not humanoidRootPart:FindFirstChild("VFX_Attachment") then
		return
	end

	local flag = p.Player ~= nil and p.Player.Character == instance
	local tag = flag and OutfitVFX.VfxTagFor(p.Player) or nil

	for _, emitter in ipairs(humanoidRootPart:GetDescendants()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local attachment

		if emitter.Parent == humanoidRootPart then
			attachment = humanoidRootPart2
		elseif emitter.Parent:IsA("Attachment") then
			attachment = humanoidRootPart2:FindFirstChild(emitter.Parent.Name)
			if not attachment or not attachment:IsA("Attachment") then
				local instance3 = Instance.fromExisting(emitter.Parent)
				instance3.Parent = humanoidRootPart2
				attachment = instance3
				track(instance, instance3) -- inferred equivalent call
			end
		end

		if attachment then
			local emitterClone = emitter:Clone()
			if tag then
				CollectionService:AddTag(emitterClone, tag)
			end
			emitterClone.Parent = attachment
			track(instance, emitterClone) -- inferred equivalent call
		end
	end
end

return OutfitVFX