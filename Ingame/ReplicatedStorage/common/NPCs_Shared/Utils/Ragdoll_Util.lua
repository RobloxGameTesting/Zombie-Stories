local RagdollUtil = {}

local byName = {
	Neck = { CFrame.new(0, 1, 0, 0, -1, 0, 1, 0, -0, 0, 0, 1), CFrame.new(0, -0.5, 0, 0, -1, 0, 1, 0, -0, 0, 0, 1) },
	["Left Shoulder"] = {
		CFrame.new(-1.3, 0.75, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		CFrame.new(0.2, 0.75, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
	},
	["Right Shoulder"] = {
		CFrame.new(1.3, 0.75, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		CFrame.new(-0.2, 0.75, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	},
	["Left Hip"] = {
		CFrame.new(-0.5, -1, 0, 0, 1, -0, -1, 0, 0, 0, 0, 1),
		CFrame.new(0, 1, 0, 0, 1, -0, -1, 0, 0, 0, 0, 1),
	},
	["Right Hip"] = {
		CFrame.new(0.5, -1, 0, 0, 1, -0, -1, 0, 0, 0, 0, 1),
		CFrame.new(0, 1, 0, 0, 1, -0, -1, 0, 0, 0, 0, 1),
	},
}

local nameSet = {
	RagdollAttachment = true,
	RagdollConstraint = true,
	ColliderPart = true,
}

local function createColliderPart(part1)
	if not part1 then return end
	local colliderPart = Instance.new("Part")
	colliderPart.Name = "ColliderPart"
	colliderPart.Size = part1.Size / 1.7

	colliderPart.CustomPhysicalProperties = PhysicalProperties.new(Enum.Material.Metal)
	colliderPart.CFrame = part1.CFrame
	colliderPart.Transparency = 1
	colliderPart.CollisionGroup = "NPCRagdoll"

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = colliderPart
	weldConstraint.Part1 = part1

	weldConstraint.Parent = colliderPart
	colliderPart.Parent = part1

	return colliderPart
end

function replaceJoints(instance)
	for _, motor6D in pairs(instance:GetDescendants()) do
		if motor6D:IsA("Motor6D") and byName[motor6D.Name] then
			motor6D.Enabled = false
			local ragdollAttachment = Instance.new("Attachment")
			local ragdollAttachment2 = Instance.new("Attachment")
			ragdollAttachment.CFrame = byName[motor6D.Name][1]
			ragdollAttachment2.CFrame = byName[motor6D.Name][2]

			ragdollAttachment.Name = "RagdollAttachment"
			ragdollAttachment2.Name = "RagdollAttachment"

			createColliderPart(motor6D.Part1)

			local ragdollConstraint = Instance.new("BallSocketConstraint")
			ragdollConstraint.Attachment0 = ragdollAttachment
			ragdollConstraint.Attachment1 = ragdollAttachment2
			ragdollConstraint.Name = "RagdollConstraint"

			ragdollConstraint.Radius = 0.15
			ragdollConstraint.LimitsEnabled = true
			ragdollConstraint.TwistLimitsEnabled = false
			ragdollConstraint.MaxFrictionTorque = 0
			ragdollConstraint.Restitution = 0
			ragdollConstraint.UpperAngle = 90
			ragdollConstraint.TwistLowerAngle = -45
			ragdollConstraint.TwistUpperAngle = 45

			if motor6D.Name == "Neck" then
				ragdollConstraint.TwistLimitsEnabled = true
				ragdollConstraint.UpperAngle = 45
				ragdollConstraint.TwistLowerAngle = -70
				ragdollConstraint.TwistUpperAngle = 70
			end

			ragdollAttachment.Parent = motor6D.Part0
			ragdollAttachment2.Parent = motor6D.Part1
			ragdollConstraint.Parent = motor6D.Parent
		end
	end
end

function RagdollUtil.Ragdoll(instance)
	replaceJoints(instance)
end

function RagdollUtil.UnRagdoll(instance)
	for _, motor6D in pairs(instance:GetDescendants()) do
		if nameSet[motor6D.Name] then
			motor6D:Destroy()
		end

		if motor6D:IsA("Motor6D") then
			motor6D.Enabled = true
		end
	end
end

return RagdollUtil