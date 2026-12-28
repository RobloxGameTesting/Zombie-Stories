local Invisicam = {}

local mode = {
	CUSTOM = 1,
	LIMBS = 2,
	MOVEMENT = 3,
	CORNERS = 4,
	CIRCLE1 = 5,
	CIRCLE2 = 6,
	LIMBMOVE = 7,
	SMART_CIRCLE = 8,
	CHAR_OUTLINE = 9,
}

Invisicam.MODE = mode
local SMART_CIRCLE = mode.SMART_CIRCLE

local nameSet = {
	Head = true,

	["Left Arm"] = true,
	["Right Arm"] = true,
	["Left Leg"] = true,
	["Right Leg"] = true,

	LeftLowerArm = true,
	RightLowerArm = true,
	LeftUpperLeg = true,
	RightUpperLeg = true,
}

local vectors = {
	Vector3.new(1, 1, -1),
	Vector3.new(1, -1, -1),
	Vector3.new(-1, -1, -1),
	Vector3.new(-1, 1, -1),
}

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local currentCamera
local currentCharacter
local v
local v2
local v3

local foundSmartCircle
local fn

local childAddedConnection
local childRemovedConnection

local dict = {}
local localTransparencyModifiers = {}
local partSet = {}

local max = math.max
local cos = math.cos
local sin = math.sin

local newVector3 = Vector3.new

local function AssertTypes(value, ...)
	local set = {}
	local text = ""
	for _, v in pairs({ ... }) do
		set[v] = true
		text ..= (text == "" and "" or " or ") .. v
	end
	local typeName = type(value)
	assert(set[typeName], text .. " type expected, got: " .. typeName)
end

local function LimbBehavior(list) -- 1 equivalent call inferred from this helper
	for k, _ in pairs(partSet) do
		list[#list + 1] = k.Position
	end
end

local function MoveBehavior(list)
	for i = 1, 3 do
		local position = v.Position
		local velocity = v.Velocity
		local halfMagnitude = newVector3(velocity.X, 0, velocity.Z).Magnitude / 2
		local product = (i - 1) * v.CFrame.lookVector * halfMagnitude
		list[#list + 1] = position + product
	end
end

local function CornerBehavior(list)
	local cframe = v.CFrame
	local p = cframe.p
	local difference = cframe - p
	local v4 = currentCharacter:GetExtentsSize() / 2
	list[#list + 1] = p
	for i = 1, #vectors do
		list[#list + 1] = p + difference * (v4 * vectors[i])
	end
end

local function CircleBehavior(list)
	local v4

	if foundSmartCircle == mode.CIRCLE1 then
		v4 = v.CFrame
	else
		local coordinateFrame = currentCamera.CoordinateFrame
		v4 = coordinateFrame - coordinateFrame.p + v.Position
	end
	list[#list + 1] = v4.p
	for i = 0, 9 do
		local angle = math.rad(36) * i
		local v5 = newVector3(cos(angle), sin(angle), 0) * 3
		list[#list + 1] = v4 * v5
	end
end

local function LimbMoveBehavior(list)
	LimbBehavior(list) -- inferred equivalent call
	MoveBehavior(list)
end

local function CharacterOutlineBehavior(list)
	local unit = v2.CFrame.upVector.unit
	local rightVectorUnit = v2.CFrame.rightVector.unit

	list[#list + 1] = v2.CFrame.p
	list[#list + 1] = v2.CFrame.p + unit
	list[#list + 1] = v2.CFrame.p - unit
	list[#list + 1] = v2.CFrame.p + rightVectorUnit
	list[#list + 1] = v2.CFrame.p - rightVectorUnit
	if v3 then
		list[#list + 1] = v3.CFrame.p
	end

	local cframe = CFrame.new(
		Vector3.zero,
		newVector3(currentCamera.CoordinateFrame.lookVector.X, 0, currentCamera.CoordinateFrame.lookVector.Z)
	)
	local position = v2 and v2.Position or v.Position

	local list2 = { v2 }
	if v3 then
		list2[#list2 + 1] = v3
	end

	for i = 1, 24 do
		local angle = 2 * math.pi * i / 24
		local vector = cframe * (newVector3(cos(angle), sin(angle), 0) * 3)

		vector = newVector3(vector.X, max(vector.Y, -2.25), vector.Z)

		local ray = Ray.new(position + vector, -3 * vector)
		local part, position2 = game.Workspace:FindPartOnRayWithWhitelist(ray, list2, false, false)

		if part then
			list[#list + 1] = position2 + 0.2 * (position - position2).unit
		end
	end
end

local function Det3x3(p, p2, x, p3, p4, y, p5, p6, z) -- 3 equivalent calls inferred from this helper
	return p * (p4 * z - y * p6) - p2 * (p3 * z - y * p5) + x * (p3 * p6 - p4 * p5)
end

local function RayIntersection(origin, vector, vector_2, vector_3)
	local cross = vector:Cross(vector_3)
	local dx = vector_2.x - origin.x
	local dy = vector_2.y - origin.y
	local dz = vector_2.z - origin.z
	local det3x3 = Det3x3( -- inferred equivalent call
		vector.x,
		-vector_3.x,
		cross.x,
		vector.y,
		-vector_3.y,
		cross.y,
		vector.z,
		-vector_3.z,
		cross.z
	)

	if det3x3 == 0 then
		return Vector3.zero
	end

	local ratio = Det3x3(dx, -vector_3.x, cross.x, dy, -vector_3.y, cross.y, dz, -vector_3.z, cross.z) / det3x3 -- inferred equivalent call
	local ratio2 = Det3x3(vector.x, dx, cross.x, vector.y, dy, cross.y, vector.z, dz, cross.z) / det3x3 -- inferred equivalent call
	local sum = origin + ratio * vector
	local sum2 = vector_2 + ratio2 * vector_3
	local sum3 = sum + 0.5 * (sum2 - sum)

	if (sum2 - sum).Magnitude < 0.25 then
		return sum3
	end
	return Vector3.zero
end

local function SmartCircleBehavior(list)
	local unit = v2.CFrame.upVector.unit
	local rightVectorUnit = v2.CFrame.rightVector.unit

	list[#list + 1] = v2.CFrame.p
	list[#list + 1] = v2.CFrame.p + unit
	list[#list + 1] = v2.CFrame.p - unit
	list[#list + 1] = v2.CFrame.p + rightVectorUnit
	list[#list + 1] = v2.CFrame.p - rightVectorUnit
	if v3 then
		list[#list + 1] = v3.CFrame.p
	end

	local difference = currentCamera.CFrame - currentCamera.CFrame.p
	local origin = Vector3.new(0, 0.5, 0) + (v2 and v2.Position or v.Position)

	for i = 1, 24 do
		local angle = math.rad(15) * i - math.pi / 2
		local v4 = newVector3(cos(angle), sin(angle), 0) * 2.5
		local vector = origin + difference * v4

		local vector_2 = vector - currentCamera.CFrame.p

		local ray = Ray.new(origin, vector - origin)
		local part, position, normal = game.Workspace:FindPartOnRayWithIgnoreList(
			ray,
			{ currentCharacter },
			false,
			false
		)
		local currentVector = vector

		if part then
			local origin2 = position + 0.1 * normal.unit
			local vector_3 = origin2 - origin
			local _magnitude = vector_3.magnitude

			local unit2 = vector_3:Cross(vector_2).unit

			local unit3 = unit2:Cross(normal).unit

			local direction = (origin2 - currentCamera.CFrame.p).unit

			if vector_3.unit:Dot(-unit3) < vector_3.unit:Dot(direction) then
				currentVector = RayIntersection(origin2, unit3, vector, vector_2)

				if currentVector.Magnitude > 0 then
					local ray2 = Ray.new(origin2, currentVector - origin2)
					local part2, position2, normal2 = game.Workspace:FindPartOnRayWithIgnoreList(
						ray2,
						{ currentCharacter },
						false,
						false
					)

					if part2 then
						currentVector = position2 + 0.1 * normal2.unit
					end
				else
					currentVector = origin2
				end
			else
				currentVector = origin2
			end

			local ray2 = Ray.new(origin, currentVector - origin)
			local part2, position2 = game.Workspace:FindPartOnRayWithIgnoreList(
				ray2,
				{ currentCharacter },
				false,
				false
			)

			if part2 then
				currentVector = position2 - 0.1 * (currentVector - origin).unit
			end
		end

		list[#list + 1] = currentVector
	end
end

local function CheckTorsoReference() -- 2 equivalent calls inferred from this helper
	if currentCharacter then
		v2 = currentCharacter:FindFirstChild("Torso")
		if not v2 then
			v2 = currentCharacter:FindFirstChild("UpperTorso")
			if not v2 then
				v2 = currentCharacter:FindFirstChild("HumanoidRootPart")
			end
		end

		v3 = currentCharacter:FindFirstChild("Head")
	end
end

local function OnCharacterAdded(character)
	if childAddedConnection then
		childAddedConnection:disconnect()
		childAddedConnection = nil
	end
	if childRemovedConnection then
		childRemovedConnection:disconnect()
		childRemovedConnection = nil
	end

	currentCharacter = character

	partSet = {}
	local function childAdded(part) -- 1 equivalent call inferred from this helper
		if part:IsA("BasePart") then
			if nameSet[part.Name] then
				partSet[part] = true
			end

			if part.Name == "Torso" or part.Name == "UpperTorso" then
				v2 = part
			end

			if part.Name == "Head" then
				v3 = part
			end
		end
	end

	local function childRemoved(child)
		partSet[child] = nil
		CheckTorsoReference() -- inferred equivalent call
	end

	childAddedConnection = character.ChildAdded:connect(childAdded)
	childRemovedConnection = character.ChildRemoved:connect(childRemoved)

	for _, child in pairs(currentCharacter:GetChildren()) do
		childAdded(child) -- inferred equivalent call
	end
end

local function OnCurrentCameraChanged() -- 1 equivalent call inferred from this helper
	local currentCamera2 = workspace.CurrentCamera
	if currentCamera2 then
		currentCamera = currentCamera2
	end
end

function Invisicam:Update()
	if not currentCharacter then return end

	if not v then
		local humanoid = currentCharacter:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Torso then
			v = humanoid.Torso
		else
			v = currentCharacter:FindFirstChild("HumanoidRootPart")
			if not v then
				return
			end
		end
		local ancestryChangedConnection
		ancestryChangedConnection = v.AncestryChanged:connect(function(p, parent)
			if p == v and not parent then
				v = nil
				if ancestryChangedConnection and ancestryChangedConnection.Connected then
					ancestryChangedConnection:Disconnect()
					ancestryChangedConnection = nil
				end
			end
		end)
	end

	if not v2 then
		CheckTorsoReference() -- inferred equivalent call
		if not v2 then
			return
		end
	end

	local list = {}
	fn(list)

	local set = {}
	local list2 = { currentCharacter }
	local function add(p) -- 2 equivalent calls inferred from this helper
		set[p] = true
		if not localTransparencyModifiers[p] then
			localTransparencyModifiers[p] = p.LocalTransparencyModifier
		end
	end

	local count = 0

	local set2 = {}

	local v4 = 0.75
	local v5 = 0.75

	local position = v3 and v3.CFrame.p or list[1]
	local cframePosition = v2 and v2.CFrame.p or list[2]
	local partsObscuringTarget = currentCamera:GetPartsObscuringTarget({ position, cframePosition }, list2)

	for i = 1, #partsObscuringTarget do
		local instance = partsObscuringTarget[i]
		count += 1
		set2[instance] = true
		for _, child in pairs(instance:GetChildren()) do
			if child:IsA("Decal") or child:IsA("Texture") then
				count += 1
				break
			end
		end
	end

	if count > 0 then
		v4 = math.pow(0.375 / count + 0.375, 1 / count)
		v5 = math.pow(0.25 / count + 0.25, 1 / count)
	end

	local partsObscuringTarget2 = currentCamera:GetPartsObscuringTarget(list, list2)

	local dict = {}

	for i = 1, #partsObscuringTarget2 do
		local instance = partsObscuringTarget2[i]

		dict[instance] = set2[instance] and v4 or v5

		if instance.Transparency < dict[instance] then
			add(instance) -- inferred equivalent call
		end

		for _, child in pairs(instance:GetChildren()) do
			if (child:IsA("Decal") or child:IsA("Texture")) and child.Transparency < dict[instance] then
				dict[child] = dict[instance]
				add(child) -- inferred equivalent call
			end
		end
	end

	for k, localTransparencyModifier in pairs(localTransparencyModifiers) do
		if set[k] then
			k.LocalTransparencyModifier = k.Transparency < 1 and (dict[k] - k.Transparency) / (1 - k.Transparency) or 0
		else
			k.LocalTransparencyModifier = localTransparencyModifier
			localTransparencyModifiers[k] = nil
		end
	end
end

function Invisicam:SetMode(smartCircle)
	AssertTypes(smartCircle, "number")
	for _, v in pairs(mode) do
		if v == smartCircle then
			foundSmartCircle = smartCircle
			fn = dict[foundSmartCircle]
			return
		end
	end
	error("Invalid mode number")
end

function Invisicam:SetCustomBehavior(customBehavior)
	AssertTypes(customBehavior, "function")
	dict[mode.CUSTOM] = customBehavior
	if foundSmartCircle == mode.CUSTOM then
		fn = customBehavior
	end
end

function Invisicam:GetObscuredParts()
	return localTransparencyModifiers
end

function Invisicam:Cleanup()
	for k, localTransparencyModifier in pairs(localTransparencyModifiers) do
		k.LocalTransparencyModifier = localTransparencyModifier
	end
end

workspace:GetPropertyChangedSignal("CurrentCamera"):connect(OnCurrentCameraChanged)
OnCurrentCameraChanged() -- inferred equivalent call

LocalPlayer.CharacterAdded:connect(OnCharacterAdded)
if LocalPlayer.Character then
	OnCharacterAdded(LocalPlayer.Character)
end

dict[mode.CUSTOM] = function() end
dict[mode.LIMBS] = LimbBehavior
dict[mode.MOVEMENT] = MoveBehavior
dict[mode.CORNERS] = CornerBehavior
dict[mode.CIRCLE1] = CircleBehavior
dict[mode.CIRCLE2] = CircleBehavior
dict[mode.LIMBMOVE] = LimbMoveBehavior
dict[mode.SMART_CIRCLE] = SmartCircleBehavior
dict[mode.CHAR_OUTLINE] = CharacterOutlineBehavior

Invisicam:SetMode(SMART_CIRCLE)

return Invisicam