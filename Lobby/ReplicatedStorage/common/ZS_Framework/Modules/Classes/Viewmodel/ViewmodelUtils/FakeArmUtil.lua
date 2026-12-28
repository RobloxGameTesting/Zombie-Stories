local Ignore = workspace:WaitForChild("Ignore")
local TweenService = game:GetService("TweenService")

local arms
local currentInstance
local lastCharacter

local FakeArmUtil = {}

FakeArmUtil.Arms = nil

FakeArmUtil.ArmOwners = {
	Left = nil,
	Right = nil,
}

function FakeArmUtil:Hide(model)
	if not arms or not model or not model.PrimaryPart then
		return
	end

	local flag = self.ArmOwners.Left == model
	local flag2 = self.ArmOwners.Right == model

	local localCFrame = model.PrimaryPart.CFrame:ToObjectSpace(arms.LeftShoulder.Part0.CFrame)

	if flag then
		arms.LeftWeld.Enabled = false

		local leftShoulderC0 = arms.LeftShoulderC0

		arms.LeftShoulder.C0 = arms.LeftShoulder.Part0.CFrame:Inverse() * model.PrimaryPart.CFrame * localCFrame
		local worldCFrame = arms.LeftShoulder.Part0.CFrame:toWorldSpace(CFrame.new(arms.LeftShoulder.C0.Position))
		arms.LeftShoulder.C0 = arms.LeftShoulder.C0 * CFrame.Angles(math.rad(-90), 0, 0)
		local cframe = CFrame.lookAt(
			worldCFrame.Position,
			arms.LeftShoulder.Part0.CFrame.Position,
			arms.Left.CFrame.UpVector
		)
			* CFrame.Angles(math.rad(90), 0, 0)
		arms.LeftShoulder.C0 = arms.LeftShoulder.Part0.CFrame:toObjectSpace(cframe)

		arms.LeftShoulder.Enabled = true

		TweenService:Create(arms.LeftShoulder, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			C0 = leftShoulderC0,
		}):Play()

		self.ArmOwners.Left = nil
	end

	if flag2 then
		arms.RightWeld.Enabled = false

		local rightShoulderC0 = arms.RightShoulderC0

		arms.RightShoulder.C0 = arms.RightShoulder.Part0.CFrame:Inverse() * model.PrimaryPart.CFrame * localCFrame
		local worldCFrame = arms.RightShoulder.Part0.CFrame:toWorldSpace(CFrame.new(arms.RightShoulder.C0.Position))
		arms.RightShoulder.C0 = arms.RightShoulder.C0 * CFrame.Angles(math.rad(-90), 0, 0)
		local cframe = CFrame.lookAt(
			worldCFrame.Position,
			arms.RightShoulder.Part0.CFrame.Position,
			arms.Right.CFrame.UpVector
		)
			* CFrame.Angles(math.rad(90), 0, 0)
		arms.RightShoulder.C0 = arms.RightShoulder.Part0.CFrame:toObjectSpace(cframe)

		arms.RightShoulder.Enabled = true

		TweenService:Create(arms.RightShoulder, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			C0 = rightShoulderC0,
		}):Play()

		self.ArmOwners.Right = nil
	end
end

function FakeArmUtil:Show(instance)
	currentInstance = instance
	local leftArm = instance["Left Arm"]
	local moveCF = leftArm.Size.Y > 3

	local character = game.Players.LocalPlayer.Character or game.Players.LocalPlayer.CharacterAdded:Wait()
	if character ~= lastCharacter then
		lastCharacter = character
		if arms then
			arms.LeftWeld:Destroy()
			arms.RightWeld:Destroy()
			arms.LeftShoulder.Enabled = true
			arms.RightShoulder.Enabled = true
			arms = nil
			FakeArmUtil.Arms = nil
		end

		self.ArmOwners.Left = nil
		self.ArmOwners.Right = nil
	end
	if currentInstance ~= instance then return end
	if not arms then
		local lastCharacterLeftArm = lastCharacter:WaitForChild("Left Arm", 5)
		if not lastCharacterLeftArm then return end
		local rightArm = lastCharacter:WaitForChild("Right Arm", 5)
		if not rightArm then return end
		local torso = lastCharacter:WaitForChild("Torso", 5)
		if not torso then return end
		local leftShoulder = torso:WaitForChild("Left Shoulder", 5)
		local rightShoulder = torso:WaitForChild("Right Shoulder", 5)
		if currentInstance ~= instance or not lastCharacter.Parent or not leftShoulder or not rightShoulder then
			return
		end
		local v = {}

		local motor6D = Instance.new("Motor6D")
		motor6D.Part1 = lastCharacterLeftArm
		motor6D.Parent = lastCharacterLeftArm

		local motor6D2 = Instance.new("Motor6D")
		motor6D2.Part1 = rightArm
		motor6D2.Parent = rightArm

		v.LeftWeld = motor6D
		v.RightWeld = motor6D2

		v.LeftShoulder = leftShoulder
		v.RightShoulder = rightShoulder

		v.LeftShoulderC0 = leftShoulder.C0
		v.RightShoulderC0 = rightShoulder.C0

		v.Left = lastCharacterLeftArm
		v.Right = rightArm

		arms = v
	end

	for _, oglArmWeld in leftArm.Parent:QueryDescendants("Motor6D") do
		if oglArmWeld.Part1 == leftArm then
			arms.OGLArmWeld = oglArmWeld
			break
		end
	end

	arms.LeftShoulder.Enabled = false
	arms.RightShoulder.Enabled = false
	arms.LeftWeld.Enabled = true
	arms.RightWeld.Enabled = true

	arms.LeftWeld.Part0 = leftArm
	arms.RightWeld.Part0 = instance:WaitForChild("Right Arm")

	arms.MoveCF = moveCF

	arms.LeftWeld.C1 = moveCF and CFrame.new(0, 1, 0) or CFrame.new()
	arms.RightWeld.C1 = moveCF and CFrame.new(0, 1, 0) or CFrame.new()

	FakeArmUtil.Arms = arms

	self.ArmOwners.Left = instance
	self.ArmOwners.Right = instance

	return arms
end

function FakeArmUtil:SetArmOwner(kind: string, armOwner)
	if not arms then return end

	self.ArmOwners[kind] = armOwner

	if kind == "Left" then
		local leftArm = armOwner:FindFirstChild("Left Arm") or armOwner:FindFirstChild("Left Arm", true)
		if leftArm then
			arms.LeftWeld.Part0 = leftArm
			local flag = leftArm.Size.Y > 3
			arms.LeftWeld.C1 = flag and CFrame.new(0, 1, 0) or CFrame.new()
		end
	elseif kind == "Right" then
		local rightArm = armOwner:FindFirstChild("Right Arm") or armOwner:FindFirstChild("Right Arm", true)
		if rightArm then
			arms.RightWeld.Part0 = rightArm
			local flag = rightArm.Size.Y > 3
			arms.RightWeld.C1 = flag and CFrame.new(0, 1, 0) or CFrame.new()
		end
	end
end

function FakeArmUtil:OwnsArm(p, key: string): boolean
	return self.ArmOwners[key] == p
end

function FakeArmUtil:GetArmOwner(key: string)
	return self.ArmOwners[key]
end

function FakeArmUtil:ReleaseArm(key: string)
	self.ArmOwners[key] = nil
end

function FakeArmUtil:ShowForArms(instance, flag: boolean, flag2: boolean)
	local character = game.Players.LocalPlayer.Character
	if arms and character ~= lastCharacter then
		arms = nil
		FakeArmUtil.Arms = nil
	end

	if not arms then
		self:Show(instance)

		if not flag then
			self.ArmOwners.Left = nil
		end
		if not flag2 then
			self.ArmOwners.Right = nil
		end
		return arms
	end

	if flag then
		self:SetArmOwner("Left", instance)

		local leftArm = instance:FindFirstChild("Left Arm") or instance:FindFirstChild("Left Arm", true)
		if leftArm then
			for _, oglArmWeld in leftArm.Parent:QueryDescendants("Motor6D") do
				if oglArmWeld.Part1 == leftArm then
					arms.OGLArmWeld = oglArmWeld
					break
				end
			end
		end
	end
	if flag2 then
		self:SetArmOwner("Right", instance)
	end

	return arms
end

return FakeArmUtil