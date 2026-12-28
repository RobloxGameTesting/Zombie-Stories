local AccessoryParts = require(script.Parent.Parent.AccessoryParts)

local Backends = {}

local function weldAttachments(firstMatchingAttachment, attachment) -- 1 equivalent call inferred from this helper
	local weld = Instance.new("Weld")
	weld.Part0 = firstMatchingAttachment.Parent
	weld.Part1 = attachment.Parent
	weld.C0 = firstMatchingAttachment.CFrame
	weld.C1 = attachment.CFrame
	weld.Parent = firstMatchingAttachment.Parent
	return weld
end

local function findFirstMatchingAttachment(instance, name)
	for _, child in ipairs(instance:GetChildren()) do
		if child:IsA("Attachment") and child.Name == name then
			return child
		elseif not child:IsA("Accoutrement") and not child:IsA("Tool") and not AccessoryParts.IsBareHandle(child) then
			local firstMatchingAttachment = findFirstMatchingAttachment(child, name)
			if firstMatchingAttachment then
				return firstMatchingAttachment
			end
		end
	end
	return nil
end

local function sourceFace(appearanceSource) -- 1 equivalent call inferred from this helper
	local head = appearanceSource and appearanceSource:FindFirstChild("Head")
	return head and head:FindFirstChildOfClass("Decal")
		or appearanceSource and appearanceSource:FindFirstChildOfClass("Decal")
end

local function applyPlayerFace(instance, appearanceSource, keepPlayerFace)
	local head = instance:FindFirstChild("Head")
	if not head then
		return
	end

	local decal = head:FindFirstChildOfClass("Decal")
	if keepPlayerFace == false then
		if decal then
			decal:Destroy()
		end
		return
	end
	local instance2 = sourceFace(appearanceSource) -- inferred equivalent call
	if not instance2 then
		return
	end

	if decal then
		decal:Destroy()
	end
	instance2:Clone().Parent = head
end

local function applyBodyColors(parent, appearanceSource) -- 1 equivalent call inferred from this helper
	local bodyColors = appearanceSource and appearanceSource:FindFirstChildOfClass("BodyColors")
	if not bodyColors then
		return
	end

	local bodyColors2 = parent:FindFirstChildOfClass("BodyColors")
	if bodyColors2 then
		bodyColors2:Destroy()
	end
	bodyColors:Clone().Parent = parent
end

local function cloneCharacterMeshes(parent, appearanceSource)
	local function cloneFrom(characterMesh)
		for _, characterMesh2 in ipairs(characterMesh:GetDescendants()) do
			if characterMesh2:IsA("CharacterMesh") then
				characterMesh2:Clone().Parent = parent
			end
		end
	end

	for _, characterMesh in ipairs(appearanceSource:GetChildren()) do
		if characterMesh:IsA("CharacterMesh") then
			characterMesh:Clone().Parent = parent
		elseif characterMesh.Name == "R6" then
			cloneFrom(characterMesh)
		end
	end
end

function Backends.AttachAccessory(parent, accessory)
	for _, part in ipairs(accessory:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = false
		end
	end

	accessory.Parent = parent
	local handle = accessory:FindFirstChild("Handle")
	local attachment = handle and handle:FindFirstChildOfClass("Attachment")
	local firstMatchingAttachment = attachment and findFirstMatchingAttachment(parent, attachment.Name)
	if firstMatchingAttachment then
		weldAttachments(firstMatchingAttachment, attachment) -- inferred equivalent call
	end
end

function Backends.ApplyBaseAppearance(p, p2): boolean
	local appearanceSource = p2.AppearanceSource
	if not appearanceSource then
		return true
	end
	applyBodyColors(p, appearanceSource) -- inferred equivalent call

	applyPlayerFace(p, appearanceSource, p2.KeepPlayerFace)
	return true
end

function Backends.ApplyPlayerAccessories(parent, p): boolean
	local appearanceSource = p.AppearanceSource
	if not appearanceSource then
		return true
	end

	for _, accessory in ipairs(appearanceSource:GetChildren()) do
		if accessory:IsA("Accessory") then
			Backends.AttachAccessory(parent, accessory:Clone())
		elseif AccessoryParts.IsBareHandle(accessory) then
			AccessoryParts.CloneOnto(parent, accessory)
		end
	end
	return true
end

function Backends.ApplyFullAvatar(parent, p)
	local appearanceSource = p.AppearanceSource
	if not appearanceSource then
		return false, "appearance source unavailable"
	end

	Backends.ApplyBaseAppearance(parent, p)
	for _, child in ipairs(appearanceSource:GetChildren()) do
		if child:IsA("Shirt") or child:IsA("Pants") or child:IsA("ShirtGraphic") then
			child:Clone().Parent = parent
		end
	end
	cloneCharacterMeshes(parent, appearanceSource)
	Backends.ApplyPlayerAccessories(parent, p)
	return true
end

return Backends