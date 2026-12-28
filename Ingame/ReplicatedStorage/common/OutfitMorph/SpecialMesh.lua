local CollectionService = game:GetService("CollectionService")

local AccessoryParts = require(script.Parent.AccessoryParts)

local SpecialMesh = {}

SpecialMesh.TAG = "OutfitMorphSpecialMesh"

local list = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }

local function bodyPartFor(instance, childName, fakeBodyParts): Instance?
	if fakeBodyParts then
		local fakebodyparts = instance:FindFirstChild("fakebodyparts")
		local part = fakebodyparts and fakebodyparts:FindFirstChild("Fake" .. childName)
		if part and part:IsA("BasePart") then
			return part
		end
	end

	local part = instance:FindFirstChild(childName)
	return if part and part:IsA("BasePart") then part else nil
end

local function removeBodyMover(instance): boolean
	return instance:IsA("BodyVelocity")
		or instance:IsA("BodyPosition")
		or instance:IsA("BodyAngularVelocity")
		or instance:IsA("BodyForce")
		or instance:IsA("BodyThrust")
		or instance:IsA("BodyGyro")
end

function SpecialMesh.Matches(instance): boolean
	return instance ~= nil
		and (instance:GetAttribute("SpecialMeshOutfit") == true or instance.Name == "XXiiOmq_TrueHyperGameriiXX")
end

function SpecialMesh.Cleanup(instance, p)
	for _, weldConstraint in ipairs(instance:GetDescendants()) do
		if
			CollectionService:HasTag(weldConstraint, SpecialMesh.TAG)
			or weldConstraint:IsA("WeldConstraint") and weldConstraint.Name:match("MeshWeld$")
		then
			weldConstraint:Destroy()
		end
	end

	for _, part in ipairs(instance:GetChildren()) do
		if part:IsA("MeshPart") and part.Name:match("Mesh$") then
			part:Destroy()
		end
	end

	for _, childName in ipairs(list) do
		local bodyPart = bodyPartFor(instance, childName, p and p.FakeBodyParts == true)
		if bodyPart then
			bodyPart.Transparency = 0
		end
	end
end

function SpecialMesh.Apply(parent, instance, p)
	SpecialMesh.Cleanup(parent, p)

	for _, child in ipairs(parent:GetChildren()) do
		if
			child:IsA("Shirt")
			or child:IsA("Pants")
			or child:IsA("CharacterMesh")
			or AccessoryParts.IsAccessory(child)
			or child.ClassName == "Hat"
		then
			child:Destroy()
		end
	end

	if not p or p.KeepPlayerFace ~= true then
		local head = parent:FindFirstChild("Head")
		local decal = head and head:FindFirstChildOfClass("Decal")
		if decal then
			decal:Destroy()
		end
	end

	for _, part in ipairs(instance:GetChildren()) do
		if not part:IsA("MeshPart") or part.Name == "HumanoidRootPart" then
			continue
		end

		local part0 = bodyPartFor(parent, part.Name, p and p.FakeBodyParts == true)
		if not part0 then
			continue
		end

		local clone = part:Clone()
		clone.Name = part.Name .. "Mesh"
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
		clone.Anchored = false
		clone.Massless = true

		for _, part2 in ipairs(clone:GetDescendants()) do
			if part2:IsA("BasePart") then
				part2.CanCollide = false
				part2.CanTouch = false
				part2.CanQuery = false
				part2.Anchored = false
				part2.Massless = true
			elseif removeBodyMover(part2) then
				part2:Destroy()
			end
		end

		CollectionService:AddTag(clone, SpecialMesh.TAG)
		clone.Parent = parent
		clone.CFrame = part0.CFrame

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Name = part.Name .. "MeshWeld"
		weldConstraint.Part0 = part0
		weldConstraint.Part1 = clone
		weldConstraint.Enabled = true
		weldConstraint.Parent = clone

		part0.Transparency = 1
	end

	for _, jointInstance in ipairs(parent:GetDescendants()) do
		if jointInstance:IsA("JointInstance") and (not jointInstance.Part0 or not jointInstance.Part1) then
			jointInstance:Destroy()
		end
	end
end

return SpecialMesh