local loaded = require(script.Parent.loader).load(script)

local RunService = game:GetService("RunService")

local Maid = loaded("Maid")

local AttributeUtils = {}

function AttributeUtils.bindToBinder(instance, attributeName, binder)
	assert(binder, "Bad binder")
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(type(attributeName) == "string", "Bad attributeName")

	local maid = Maid.new()

	local function syncAttribute()
		if instance:GetAttribute(attributeName) then
			if RunService:IsClient() then
				binder:BindClient(instance)
			else
				binder:Bind(instance)
			end
		elseif RunService:IsClient() then
			binder:UnbindClient(instance)
		else
			binder:Unbind(instance)
		end
	end
	maid:GiveTask(instance:GetAttributeChangedSignal(attributeName):Connect(syncAttribute))

	local function syncBoundClass()
		if binder:Get(instance) then
			instance:SetAttribute(attributeName, true)
		else
			instance:SetAttribute(attributeName, false)
		end
	end
	maid:GiveTask(binder:ObserveInstance(instance, syncBoundClass))

	if binder:Get(instance) or instance:GetAttribute(attributeName) then
		instance:SetAttribute(attributeName, true)
		if RunService:IsClient() then
			binder:BindClient(instance)
		else
			binder:Bind(instance)
		end
	else
		instance:SetAttribute(attributeName, false)
	end

	maid:GiveTask(function()
		maid:DoCleaning()

		instance:SetAttribute(attributeName, nil)
	end)

	return maid
end

function AttributeUtils.initAttribute(instance, attributeName, value)
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(typeof(attributeName) == "string", "Bad attributeName")

	local attribute = instance:GetAttribute(attributeName)
	if attribute == nil then
		instance:SetAttribute(attributeName, value)
		attribute = value
	end
	return attribute
end

function AttributeUtils.getAttribute(instance, attributeName, value)
	local attribute = instance:GetAttribute(attributeName)
	if attribute == nil then
		return value
	end

	return attribute
end

return AttributeUtils