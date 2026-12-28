local function UpdateC0IfChanged(hip, c0: CFrame, isLocalPlayer: boolean?): boolean
	local hipC0 = hip.C0
	local maxDistance = if isLocalPlayer then 0.0001 else 0.005
	local v = if isLocalPlayer then 0.0001 else 0.005
	local distance = (c0.Position - hipC0.Position).Magnitude
	if maxDistance < distance then
		hip.C0 = c0
		return true
	end

	local remaining = 1 - hipC0.LookVector:Dot(c0.LookVector)
	local remaining2 = 1 - hipC0.UpVector:Dot(c0.UpVector)
	if v < remaining or v < remaining2 then
		hip.C0 = c0
		return true
	end

	return false
end

local function SolveArmIK(cframe, p, upperArmLength, lowerArmLength, shoulder, kind: string)
	local cframe2
	if kind == "Left" then
		cframe2 = cframe * CFrame.new(0, 0, shoulder.X)
	elseif kind == "Right" then
		cframe2 = cframe * CFrame.new(0, 0, -shoulder.X)
	end
	local localPoint = cframe2:pointToObjectSpace(p)
	local unit = localPoint.unit
	local magnitude = localPoint.magnitude

	local cross = Vector3.new(0, 0, -1):Cross(unit)
	local angle = math.acos(-unit.Z)
	local cframe3 = cframe2 * CFrame.fromAxisAngle(cross, angle)

	if math.max(lowerArmLength, upperArmLength) - math.min(lowerArmLength, upperArmLength) > magnitude then
		return
			cframe3 * CFrame.new(
				0,
				0,
				math.max(lowerArmLength, upperArmLength) - math.min(lowerArmLength, upperArmLength) - magnitude
			),
			math.rad(-90),
			math.pi
	end

	if magnitude > upperArmLength + lowerArmLength then
		return cframe3, math.rad(90), 0, magnitude
	end

	local v = -math.acos(
		(-(lowerArmLength * lowerArmLength) + upperArmLength * upperArmLength + magnitude * magnitude)
			/ (2 * upperArmLength * magnitude)
	)
	local angle2 = math.acos(
		(lowerArmLength * lowerArmLength - upperArmLength * upperArmLength + magnitude * magnitude)
			/ (2 * lowerArmLength * magnitude)
	)

	return cframe3, v + math.pi / 2, angle2 - v
end

local function SolveLegIK(cframe, p, upperLegLength, lowerLegLength, hip)
	local cframe2 = cframe * CFrame.new(-hip.X, 0, 0)
	local localPoint = cframe2:pointToObjectSpace(p)
	local unit = localPoint.unit
	local magnitude = localPoint.magnitude

	local cross = Vector3.new(0, 0, -1):Cross(-unit)
	local angle = math.acos(-unit.Z)
	local product = cframe2 * CFrame.fromAxisAngle(cross, angle):Inverse()

	if math.max(lowerLegLength, upperLegLength) - math.min(lowerLegLength, upperLegLength) > magnitude then
		return
			product * CFrame.new(
				0,
				0,
				math.max(lowerLegLength, upperLegLength) - math.min(lowerLegLength, upperLegLength) - magnitude
			),
			math.rad(-90),
			math.pi
	end

	if magnitude > upperLegLength + lowerLegLength then
		return product, math.rad(90), 0, magnitude
	end

	local v = -math.acos(
		(-(lowerLegLength * lowerLegLength) + upperLegLength * upperLegLength + magnitude * magnitude)
			/ (2 * upperLegLength * magnitude)
	)
	local angle2 = math.acos(
		(lowerLegLength * lowerLegLength - upperLegLength * upperLegLength + magnitude * magnitude)
			/ (2 * lowerLegLength * magnitude)
	)

	return product, math.pi / 2 - v, -(angle2 - v)
end

local function WorldCFrameToC0ObjectSpace(joint, cframe) -- 4 equivalent calls inferred from this helper
	local part0CFrame = joint.Part0.CFrame
	local c1 = joint.C1
	return part0CFrame:inverse() * cframe * c1
end

local R6IK = {}
R6IK.__index = R6IK

local function requireChild(parent, childName: string, className: string): Instance?
	local instance = parent:FindFirstChild(childName) or parent:WaitForChild(childName, 5)
	if not instance then
		error(
			string.format(
				"[R6IK] Missing required R6 instance %s.%s after %d seconds",
				parent:GetFullName(),
				childName,
				5
			),
			2
		)
	end
	if not instance:IsA(className) then
		error(
			string.format(
				"[R6IK] Expected %s.%s to be a %s, got %s",
				parent:GetFullName(),
				childName,
				className,
				instance.ClassName
			),
			2
		)
	end
	return instance
end

function R6IK.New(instance, isLocalPlayer: boolean?)
	local self = setmetatable({}, R6IK)

	self.isLocalPlayer = isLocalPlayer or false
	self.Torso = requireChild(instance, "Torso", "BasePart")
	self.Head = requireChild(instance, "Head", "BasePart")
	self.HumanoidRootPart = requireChild(instance, "HumanoidRootPart", "BasePart")
	self.LeftArm = requireChild(instance, "Left Arm", "BasePart")
	self.RightArm = requireChild(instance, "Right Arm", "BasePart")
	self.LeftLeg = requireChild(instance, "Left Leg", "BasePart")
	self.RightLeg = requireChild(instance, "Right Leg", "BasePart")

	self.Motor6Ds = {
		["Left Shoulder"] = requireChild(self.Torso, "Left Shoulder", "Motor6D"),
		["Right Shoulder"] = requireChild(self.Torso, "Right Shoulder", "Motor6D"),
		["Left Hip"] = requireChild(self.Torso, "Left Hip", "Motor6D"),
		["Right Hip"] = requireChild(self.Torso, "Right Hip", "Motor6D"),
		Neck = requireChild(self.Torso, "Neck", "Motor6D"),
		RootJoint = requireChild(self.HumanoidRootPart, "RootJoint", "Motor6D"),
	}

	self.C0s = {
		["Left Shoulder"] = self.Motor6Ds["Left Shoulder"].C0,
		["Right Shoulder"] = self.Motor6Ds["Right Shoulder"].C0,
		["Left Hip"] = self.Motor6Ds["Left Hip"].C0,
		["Right Hip"] = self.Motor6Ds["Right Hip"].C0,
		Neck = self.Motor6Ds.Neck.C0,
		RootJoint = self.Motor6Ds.RootJoint.C0,
	}

	self.C1s = {
		["Left Shoulder"] = self.Motor6Ds["Left Shoulder"].C1,
		["Right Shoulder"] = self.Motor6Ds["Right Shoulder"].C1,
		["Left Hip"] = self.Motor6Ds["Left Hip"].C1,
		["Right Hip"] = self.Motor6Ds["Right Hip"].C1,
		RootJoint = self.Motor6Ds.RootJoint.C1,
	}

	self.Part0s = {
		["Left Shoulder"] = self.Motor6Ds["Left Shoulder"].Part0,
		["Right Shoulder"] = self.Motor6Ds["Right Shoulder"].Part0,
		["Left Hip"] = self.Motor6Ds["Left Hip"].Part0,
		["Right Hip"] = self.Motor6Ds["Right Hip"].Part0,
		RootJoint = self.Motor6Ds.RootJoint.Part0,
	}

	self.Part1s = {
		["Left Shoulder"] = self.Motor6Ds["Left Shoulder"].Part1,
		["Right Shoulder"] = self.Motor6Ds["Right Shoulder"].Part1,
		["Left Hip"] = self.Motor6Ds["Left Hip"].Part1,
		["Right Hip"] = self.Motor6Ds["Right Hip"].Part1,
		RootJoint = self.Motor6Ds.RootJoint.Part1,
	}

	self.LeftUpperArmLength = 1
	self.LeftLowerArmLength = 1

	self.RightUpperArmLength = 1
	self.RightLowerArmLength = 1

	self.LeftUpperLegLength = 1
	self.LeftLowerLegLength = 1

	self.RightUpperLegLength = 1
	self.RightLowerLegLength = 1

	return self
end

function R6IK:ArmIK(kind: string, p)
	if kind == "Left" then
		local cframe = self.Torso.CFrame * self.C0s["Left Shoulder"]
		local leftShoulder = self.C1s["Left Shoulder"]

		local solveArmIK, rx, rx2 = SolveArmIK(
			cframe, p, self.LeftUpperArmLength, self.LeftLowerArmLength, leftShoulder, kind
		)

		local cframe2 = CFrame.Angles(rx, 0, 0)
		local cframe3 = CFrame.Angles(rx2, 0, 0)

		local cframe4 = solveArmIK * cframe2 * CFrame.new(0, -self.LeftUpperArmLength * 0.5, 0)

		local cframe5 = cframe4
			* CFrame.new(0, -self.LeftUpperArmLength * 0.5, 0)
			* cframe3
			* CFrame.new(0, -self.LeftLowerArmLength * 0.5, 0)
			* CFrame.new(0, (self.LeftArm.Size.Y - self.LeftLowerArmLength) * 0.5, 0)

		self.Motor6Ds["Left Shoulder"].C0 = WorldCFrameToC0ObjectSpace(self.Motor6Ds["Left Shoulder"], cframe5) -- inferred equivalent call
	elseif kind == "Right" then
		local cframe = self.Torso.CFrame * self.C0s["Right Shoulder"]
		local rightShoulder = self.C1s["Right Shoulder"]

		local solveArmIK, rx, rx2 = SolveArmIK(
			cframe, p, self.RightUpperArmLength, self.RightLowerArmLength, rightShoulder, kind
		)

		local cframe2 = CFrame.Angles(rx, 0, 0)
		local cframe3 = CFrame.Angles(rx2, 0, 0)

		local cframe4 = solveArmIK * cframe2 * CFrame.new(0, -self.RightUpperArmLength * 0.5, 0)

		local cframe5 = cframe4
			* CFrame.new(0, -self.RightUpperArmLength * 0.5, 0)
			* cframe3
			* CFrame.new(0, -self.RightLowerArmLength * 0.5, 0)
			* CFrame.new(0, (self.RightArm.Size.Y - self.RightLowerArmLength) * 0.5, 0)

		self.Motor6Ds["Right Shoulder"].C0 = WorldCFrameToC0ObjectSpace(self.Motor6Ds["Right Shoulder"], cframe5) -- inferred equivalent call
	end
end

function R6IK:LegIK(kind: string, p)
	if kind == "Left" then
		local cframe = self.Torso.CFrame * self.C0s["Left Hip"]
		local leftHip = self.C1s["Left Hip"]
		local solveLegIK, rx, rx2 = SolveLegIK(
			cframe * CFrame.Angles(0, math.rad(90), 0),
			p,
			self.LeftUpperLegLength,
			self.LeftLowerLegLength,
			leftHip
		)

		local cframe2 = CFrame.Angles(rx, 0, 0)
		local cframe3 = CFrame.Angles(rx2, 0, 0)

		local cframe4 = solveLegIK * cframe2 * CFrame.new(0, -self.LeftUpperLegLength * 0.5, 0)

		local cframe5 = cframe4
			* CFrame.new(0, -self.LeftUpperLegLength * 0.5, 0)
			* cframe3
			* CFrame.new(0, -self.LeftLowerLegLength * 0.5, 0)
			* CFrame.new(0, (self.LeftLeg.Size.Y - self.LeftLowerLegLength) * 0.5, 0)

		local worldCFrameToC0ObjectSpace = WorldCFrameToC0ObjectSpace(self.Motor6Ds["Left Hip"], cframe5) -- inferred equivalent call
		UpdateC0IfChanged(self.Motor6Ds["Left Hip"], worldCFrameToC0ObjectSpace, self.isLocalPlayer)
	elseif kind == "Right" then
		local cframe = self.Torso.CFrame * self.C0s["Right Hip"]
		local rightHip = self.C1s["Right Hip"]
		local solveLegIK, rx, rx2 = SolveLegIK(
			cframe * CFrame.Angles(0, math.rad(-90), 0),
			p,
			self.RightUpperLegLength,
			self.RightLowerLegLength,
			rightHip
		)

		local cframe2 = CFrame.Angles(rx, 0, 0)
		local cframe3 = CFrame.Angles(rx2, 0, 0)

		local cframe4 = solveLegIK * cframe2 * CFrame.new(0, -self.RightUpperLegLength * 0.5, 0)

		local cframe5 = cframe4
			* CFrame.new(0, -self.RightUpperLegLength * 0.5, 0)
			* cframe3
			* CFrame.new(0, -self.RightLowerLegLength * 0.5, 0)
			* CFrame.new(0, (self.RightLeg.Size.Y - self.RightLowerLegLength) * 0.5, 0)

		local worldCFrameToC0ObjectSpace = WorldCFrameToC0ObjectSpace(self.Motor6Ds["Right Hip"], cframe5) -- inferred equivalent call
		UpdateC0IfChanged(self.Motor6Ds["Right Hip"], worldCFrameToC0ObjectSpace, self.isLocalPlayer)
	end
end

return R6IK