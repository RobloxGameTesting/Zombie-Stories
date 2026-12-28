local HolsterPlacement = require(script.Parent.HolsterPlacement)

local slots = {
	{
		attr = "HolsterPrimary",
		part = "Torso",
		c0 = CFrame.new(
			0.15633, 0.45016, 0.56081,
			0.00045, -0.70804, 0.70617,
			0.00025, -0.70617, -0.70804,
			1, 0.0005, -0.00015
		),
	},
	{
		attr = "HolsterSecondary",
		part = "Right Leg",
		c0 = CFrame.new(
			0.45074, 0.29878, -0.00716,
			0.99832, 0.02504, -0.05233,
			0.00457, -0.93317, -0.3594,
			-0.05784, 0.35855, -0.93172
		),
	},
	{
		attr = "HolsterMelee",
		part = "Torso",
		c0 = CFrame.new(
			-0.8, -0.3, 0.45,
			-0.01994, -0.00004, -0.9998,
			-0.04575, 0.99895, 0.00087,
			0.99875, 0.04575, -0.01992
		),
	},
}

local nameSet = { ["Left Arm"] = true, ["Right Arm"] = true, Head = true, HumanoidRootPart = true }

local slotsByAttr = {}
for _, slot in slots do
	slotsByAttr[slot.attr] = slot
end

local function prepareGun(instance)
	for _, child in instance:GetChildren() do
		if
			nameSet[child.Name]
			or child:IsA("Configuration")
			or child:IsA("Humanoid")
			or child:IsA("AnimationController")
		then
			child:Destroy()
		end
	end

	local part = instance:FindFirstChild("Handle", true)
	if not part or not part:IsA("BasePart") then
		local weapon = instance:FindFirstChild("Weapon") or instance:FindFirstChild("KeyParts")
		part = weapon and (weapon.PrimaryPart or weapon:FindFirstChildWhichIsA("BasePart", true))
	end
	if not part or not part:IsA("BasePart") then
		return nil
	end

	local descendants = instance:GetDescendants()
	for _, descendant in descendants do
		if
			descendant:IsA("Motor6D")
			or descendant:IsA("Weld")
			or descendant:IsA("WeldConstraint")
			or descendant:IsA("Sound")
		then
			descendant:Destroy()
		elseif descendant:IsA("Light") then
			descendant.Shadows = false
		end
	end
	for _, part2 in descendants do
		if part2:IsA("BasePart") then
			part2.Anchored = false
			part2.CanCollide = false
			part2.CanTouch = false
			part2.CanQuery = false
			part2.Massless = true
			part2.CastShadow = false
			if part2 ~= part then
				local weld = Instance.new("Weld")
				weld.Part0 = part
				weld.Part1 = part2
				weld.C0 = part.CFrame:Inverse() * part2.CFrame
				weld.Parent = part
			end
		end
	end

	return part
end

local HolsterModel = { Slots = slots }

function HolsterModel.Prepare(instance)
	local handle = prepareGun(instance)
	if not handle then
		return false
	end
	local corners = HolsterPlacement.collectCorners(instance, handle)
	if #corners == 0 then
		return false
	end
	return { handle = handle, corners = corners }
end

function HolsterModel.Detach(instance, parent, state)
	if state then
		if state.weld then
			state.weld:Destroy()
			state.weld = nil
		end
		state.handle.Anchored = true
	end
	instance.Parent = parent
end

function HolsterModel.Install(instance, instance2, name, parent, state): boolean
	local slot = slotsByAttr[name]
	local part = slot and instance2:FindFirstChild(slot.part)
	if not part or not part:IsA("BasePart") then
		return false
	end
	state = state or HolsterModel.Prepare(instance)
	if not state then
		return false
	end
	local handle = state.handle
	local calculated = HolsterPlacement.calculate(state.corners, part.Size, slot.c0, slot.attr)
	if not calculated then
		return false
	end
	instance.Name = name
	HolsterModel.Detach(instance, nil, state)

	instance:PivotTo(part.CFrame * calculated * handle.CFrame:Inverse() * instance:GetPivot())
	local weld = Instance.new("Weld")
	weld.Part0 = part
	weld.Part1 = handle
	weld.C0 = calculated
	weld.Parent = handle
	state.weld = weld
	handle.Anchored = false
	instance.Parent = parent
	return true
end

return HolsterModel