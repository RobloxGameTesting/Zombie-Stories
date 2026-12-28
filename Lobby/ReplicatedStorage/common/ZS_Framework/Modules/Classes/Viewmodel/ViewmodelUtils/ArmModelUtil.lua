local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local assets = ReplicatedStorage.common:WaitForChild("SharedResources"):WaitForChild("Assets")
local Controllers = script.Parent.Parent.Parent.Parent.Controllers

local module
local function GetTransparencyUtil() -- 2 equivalent calls inferred from this helper
	if module then return module end
	local cameraController = Controllers:FindFirstChild("CameraController")
	if cameraController then
		local cameraUtils = cameraController:FindFirstChild("CameraUtils")
		if cameraUtils then
			local transparencyUtil = cameraUtils:FindFirstChild("TransparencyUtil")
			if transparencyUtil then
				module = require(transparencyUtil)
			end
		end
	end
	return module
end

local ArmModelUtil = {}

local function GetPlayerAppearance()
	local localPlayer = Players.LocalPlayer
	local character = localPlayer and localPlayer.Character

	local color = Color3.fromRGB(255, 204, 153)
	local shirtTemplate

	if character then
		local bodyColors = character:FindFirstChildOfClass("BodyColors")
		if bodyColors then
			color = bodyColors.RightArmColor3 or bodyColors.LeftArmColor3 or color
		else
			local rightArm = character:FindFirstChild("Right Arm")
			if rightArm then
				color = rightArm.Color
			end
		end

		local shirt = character:FindFirstChildOfClass("Shirt")
		if shirt and shirt.ShirtTemplate and shirt.ShirtTemplate ~= "" then
			shirtTemplate = shirt.ShirtTemplate
		end
	end

	return color, shirtTemplate
end

local function ApplyPlayerAppearance(instance) -- 2 equivalent calls inferred from this helper
	local playerAppearance, texture = GetPlayerAppearance()

	instance.Color = playerAppearance

	local clothing = instance:FindFirstChild("Clothing")
	if clothing and clothing:IsA("Decal") then
		if texture then
			clothing.Texture = texture
		else
			clothing.Transparency = 1
		end
	end
end

local state = {
	RightHidden = false,
	LeftHidden = false,
	RightArm = nil,
	LeftArm = nil,
}

local function HideRealArms(a: boolean, b: boolean)
	local localPlayer = Players.LocalPlayer
	local character = localPlayer and localPlayer.Character
	if not character then return end
	local transparencyUtil = GetTransparencyUtil() -- inferred equivalent call
	if a then
		local rightArm = character:FindFirstChild("Right Arm")
		if rightArm then
			rightArm.LocalTransparencyModifier = 1
			state.RightArm = rightArm
			state.RightHidden = true

			if transparencyUtil and transparencyUtil.CustomList then
				transparencyUtil.CustomList["Right Arm"] = 1
			end
		end
	end

	if b then
		local leftArm = character:FindFirstChild("Left Arm")
		if leftArm then
			leftArm.LocalTransparencyModifier = 1
			state.LeftArm = leftArm
			state.LeftHidden = true

			if transparencyUtil and transparencyUtil.CustomList then
				transparencyUtil.CustomList["Left Arm"] = 1
			end
		end
	end
end

local function ShowRealArms(hasRight: boolean, hasLeft: boolean)
	local transparencyUtil = GetTransparencyUtil() -- inferred equivalent call
	local minTransparency = transparencyUtil and transparencyUtil.MinTransparency or 0

	if hasRight and state.RightHidden then
		if state.RightArm and state.RightArm.Parent then
			state.RightArm.LocalTransparencyModifier = minTransparency
		end
		state.RightHidden = false
		state.RightArm = nil

		if transparencyUtil and transparencyUtil.CustomList then
			transparencyUtil.CustomList["Right Arm"] = 0
		end
	end

	if hasLeft and state.LeftHidden then
		if state.LeftArm and state.LeftArm.Parent then
			state.LeftArm.LocalTransparencyModifier = minTransparency
		end
		state.LeftHidden = false
		state.LeftArm = nil

		if transparencyUtil and transparencyUtil.CustomList then
			transparencyUtil.CustomList["Left Arm"] = 0
		end
	end
end

local assets2 = {
	Right = nil,
	Left = nil,
}

local function GetArmTemplate(key: string) -- 3 equivalent calls inferred from this helper
	if assets2[key] then
		return assets2[key]
	end

	local childName = key .. "Arm"
	local asset = assets:FindFirstChild(childName)

	if asset then
		assets2[key] = asset
		return asset
	end
	warn("[ArmModelUtil] Could not find arm template: " .. childName)
	return nil
end

ArmModelUtil.ViewmodelArms = {}

function ArmModelUtil:AttachArms(parent, flag: boolean, flag2: boolean, flag3: boolean?)
	print(string.format(
		"[ArmModelUtil-DEBUG] AttachArms called: viewmodel=%s, attachRight=%s, attachLeft=%s, mirrorLeft=%s",
		parent and parent.Name or "nil",
		tostring(flag),
		tostring(flag2),
		tostring(flag3)
	))

	if not parent then
		warn("[ArmModelUtil] Cannot attach arms - viewmodel is nil")
		return {}
	end

	self:DetachArms(parent)

	HideRealArms(flag, flag2)

	local viewmodelArm = {
		Right = nil,
		Left = nil,
		RightWeld = nil,
		LeftWeld = nil,
	}

	if flag then
		local rightArm = parent:FindFirstChild("Right Arm")
		if rightArm then
			local armTemplate = GetArmTemplate("Right") -- inferred equivalent call
			if armTemplate then
				local armModelRight = armTemplate:Clone()
				armModelRight.Name = "ArmModel_Right"
				armModelRight.CanCollide = false
				armModelRight.Anchored = false
				ApplyPlayerAppearance(armModelRight) -- inferred equivalent call

				local armModelWeld = Instance.new("Motor6D")
				armModelWeld.Name = "ArmModelWeld"
				armModelWeld.Part0 = rightArm
				armModelWeld.Part1 = armModelRight

				armModelWeld.C0 = CFrame.new(0, 0, 0)
				armModelWeld.C1 = CFrame.new(0, 0, 0)
				armModelWeld.Parent = armModelRight

				armModelRight.Parent = parent

				viewmodelArm.Right = armModelRight
				viewmodelArm.RightWeld = armModelWeld
			end
		end
	end

	if flag2 then
		local arm, armTemplate

		if flag3 then
			arm = parent:FindFirstChild("Right Arm")
			armTemplate = GetArmTemplate("Right") -- inferred equivalent call
		else
			arm = parent:FindFirstChild("Left Arm")
			armTemplate = GetArmTemplate("Left") -- inferred equivalent call
		end

		if arm and armTemplate then
			local armModelLeft = armTemplate:Clone()
			armModelLeft.Name = "ArmModel_Left"
			armModelLeft.CanCollide = false
			armModelLeft.Anchored = false

			if flag3 then
				local fileMesh = armModelLeft:FindFirstChildOfClass("FileMesh")
					or armModelLeft:FindFirstChildOfClass("SpecialMesh")
				if fileMesh then
					fileMesh.Scale = Vector3.new(-1, 1, 1)
				end
			end
			ApplyPlayerAppearance(armModelLeft) -- inferred equivalent call

			local armModelWeld = Instance.new("Motor6D")
			armModelWeld.Name = "ArmModelWeld"
			armModelWeld.Part0 = arm
			armModelWeld.Part1 = armModelLeft

			if flag3 then
				armModelWeld.C0 = CFrame.Angles(0, -math.pi, 0)
			else
				armModelWeld.C0 = CFrame.new(0, 0, 0)
			end
			armModelWeld.C1 = CFrame.new(0, 0, 0)
			armModelWeld.Parent = armModelLeft

			armModelLeft.Parent = parent

			viewmodelArm.Left = armModelLeft
			viewmodelArm.LeftWeld = armModelWeld
		end
	end

	self.ViewmodelArms[parent] = viewmodelArm

	print(string.format(
		"[ArmModelUtil-DEBUG] AttachArms complete: Right=%s, Left=%s",
		viewmodelArm.Right and "attached" or "none",
		viewmodelArm.Left and "attached" or "none"
	))

	return viewmodelArm
end

function ArmModelUtil:DetachArms(key)
	local viewmodelArm = self.ViewmodelArms[key]
	if not viewmodelArm then
		return
	end

	local hasRight = viewmodelArm.Right ~= nil
	local hasLeft = viewmodelArm.Left ~= nil

	if viewmodelArm.Right then
		viewmodelArm.Right:Destroy()
	end
	if viewmodelArm.Left then
		viewmodelArm.Left:Destroy()
	end

	self.ViewmodelArms[key] = nil

	ShowRealArms(hasRight, hasLeft)
end

function ArmModelUtil:GetArms(key)
	return self.ViewmodelArms[key]
end

function ArmModelUtil:HasArms(key): boolean
	local viewmodelArm = self.ViewmodelArms[key]
	return viewmodelArm ~= nil and (viewmodelArm.Right ~= nil or viewmodelArm.Left ~= nil)
end

function ArmModelUtil:SetArmVisibility(key, flag: boolean, flag2: boolean)
	local viewmodelArm = self.ViewmodelArms[key]
	if not viewmodelArm then
		return
	end

	if viewmodelArm.Right then
		viewmodelArm.Right.Transparency = if flag then 0 else 1
	end
	if viewmodelArm.Left then
		viewmodelArm.Left.Transparency = if flag2 then 0 else 1
	end
end

return ArmModelUtil