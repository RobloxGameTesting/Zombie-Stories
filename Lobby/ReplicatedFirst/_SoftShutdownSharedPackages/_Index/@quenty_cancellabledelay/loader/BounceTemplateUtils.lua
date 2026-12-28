local BounceTemplate = script.Parent.BounceTemplate

local BounceTemplateUtils = {}

function BounceTemplateUtils.isBounceTemplate(objectValue): boolean
	return objectValue:GetAttribute("IsBounceTemplate", true) == true
end

function BounceTemplateUtils.getTarget(objectValue)
	if not BounceTemplateUtils.isBounceTemplate(objectValue) then
		return nil
	end

	if objectValue:IsA("ObjectValue") then
		return objectValue.Value
	end
	local bounceTarget = objectValue:FindFirstChild("BounceTarget")
	if bounceTarget then
		return bounceTarget.Value
	end
	warn("[BounceTemplateUtils.getTarget] - Bounce template without BounceTarget")
	return nil
end

function BounceTemplateUtils.create(target, linkName)
	assert(typeof(target) == "Instance", "Bad target")
	assert(type(linkName) == "string", "Bad linkName")

	local bounceTemplateClone = BounceTemplate:Clone()
	bounceTemplateClone:SetAttribute("IsBounceTemplate", true)
	bounceTemplateClone.Name = linkName

	local bounceTarget = Instance.new("ObjectValue")
	bounceTarget.Name = "BounceTarget"
	bounceTarget.Value = target
	bounceTarget.Parent = bounceTemplateClone

	return bounceTemplateClone
end

function BounceTemplateUtils.createLink(target, linkName)
	assert(typeof(target) == "Instance", "Bad target")
	assert(type(linkName) == "string", "Bad linkName")

	local objectValue = Instance.new("ObjectValue")
	objectValue.Name = linkName
	objectValue.Value = target
	objectValue:SetAttribute("IsBounceTemplate", true)

	return objectValue
end

return BounceTemplateUtils