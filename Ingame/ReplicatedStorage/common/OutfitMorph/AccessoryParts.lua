local AccessoryParts = {}

AccessoryParts.Tag = "_IndependentAccessory"

function AccessoryParts.IsBareHandle(part): boolean
	return part:IsA("BasePart") and part:GetAttribute("_IndependentAccessory") == true
end

function AccessoryParts.IsAccessory(accessory)
	return accessory:IsA("Accessory") or AccessoryParts.IsBareHandle(accessory)
end

function AccessoryParts.GetHandle(instance)
	if AccessoryParts.IsBareHandle(instance) then
		return instance
	end
	local handle = instance:FindFirstChild("Handle")
	return if handle and handle:IsA("BasePart") then handle else nil
end

function AccessoryParts.FindBodyAttachment(instance, childName: string): Instance?
	for _, part in ipairs(instance:GetChildren()) do
		if part:IsA("BasePart") and not AccessoryParts.IsBareHandle(part) then
			local attachment = part:FindFirstChild(childName)
			if attachment and attachment:IsA("Attachment") then
				return attachment
			end
		end
	end
	return nil
end

function AccessoryParts.Weld(instance, part0): boolean
	for _, attachment in ipairs(part0:GetChildren()) do
		if attachment:IsA("Attachment") then
			local bodyAttachment = AccessoryParts.FindBodyAttachment(instance, attachment.Name)
			if bodyAttachment then
				local accessoryWeld = part0:FindFirstChild("AccessoryWeld")
				if accessoryWeld then
					accessoryWeld:Destroy()
				end
				part0.CFrame = bodyAttachment.WorldCFrame * attachment.CFrame:Inverse()
				local accessoryWeld2 = Instance.new("Weld")
				accessoryWeld2.Name = "AccessoryWeld"
				accessoryWeld2.Part0 = part0
				accessoryWeld2.C0 = attachment.CFrame
				accessoryWeld2.Part1 = bodyAttachment.Parent
				accessoryWeld2.C1 = bodyAttachment.CFrame
				accessoryWeld2.Parent = part0
				return true
			end
		end
	end
	return false
end

function AccessoryParts.AttachBare(parent, instance)
	local handle = AccessoryParts.GetHandle(instance)
	if not handle then
		instance:Destroy()
		return nil
	end
	handle.Parent = nil
	handle.Name = instance.Name
	instance:Destroy()

	for _, descendant in ipairs(handle:GetDescendants()) do
		if descendant:IsA("WrapLayer") or descendant:IsA("JointInstance") then
			descendant:Destroy()
		end
	end
	handle:SetAttribute("_IndependentAccessory", true)
	handle.Anchored = false
	handle.CanCollide = false

	handle.CanQuery = false
	handle.CanTouch = false
	handle.Massless = true

	if not AccessoryParts.Weld(parent, handle) then
		handle:Destroy()
		return nil
	end
	handle.Parent = parent
	return handle
end

function AccessoryParts.CloneOnto(parent, instance)
	local clone = instance:Clone()
	if not AccessoryParts.Weld(parent, clone) then
		clone:Destroy()
		return nil
	end
	clone.Anchored = false
	clone.Parent = parent
	return clone
end

return AccessoryParts