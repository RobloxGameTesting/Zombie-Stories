local AttachmentProperties = {}

for _, moduleScript in script:GetChildren() do
	local module = require(moduleScript)
	for k, attachmentProperty in module do
		AttachmentProperties[k] = attachmentProperty
	end
end

for name, _ in pairs(AttachmentProperties) do
	AttachmentProperties[name].Name = name
end

return AttachmentProperties