local AttachmentObject = require("@self/AttachmentObject")
local Table = require("@game/ReplicatedStorage/common/Table")

local AttachmentsRoot = {}
AttachmentsRoot.__index = AttachmentsRoot

function AttachmentsRoot.new(options, p)
	local self = { IsRoot = true }
	setmetatable(self, AttachmentsRoot)

	self.Nodes = {}

	self.AttachmentNodeData = options.AttachmentNodeData

	if not self.AttachmentNodeData then
		warn(("[AttachmentsRoot] Missing AttachmentNodeData for weapon '%s'. Check if the config has BaseConfig defined or if the weapon name matches the item database."):format(
			options.WeaponName or "unknown"
		))
		return self
	end

	local dict = {}

	for k, attachmentNodeData in self.AttachmentNodeData do
		dict[attachmentNodeData.Name] = k
		self:AddNode(k)
	end

	if options.BaseAttachments then
		for k, baseAttachment in options.BaseAttachments do
			local entry = dict[k]
			if entry then
				self:SetNodeAttachment(entry, baseAttachment)
			else
				warn(("No node found with the name '%s'"):format(k))
			end
		end
	end

	if p then
		self:Deserialize(p)
	end

	return self
end

function AttachmentsRoot:AddNode(key: number)
	self.Nodes[key] = { ConnectedAttachment = nil }
end

function AttachmentsRoot:RemoveNode(key: number)
	self.Nodes[key] = nil
end

function AttachmentsRoot:SetNodeAttachment(key: number, baseAttachment: number)
	local attachmentNodeData = self:GetAttachmentNodeData()
	local v = attachmentNodeData and attachmentNodeData[key]

	if not v then
		self:RemoveNode(key)
		warn(("[AttachmentsRoot] Node '%s' no longer exists on this weapon; unequipping its attachment."):format(tostring(key)))
		return
	end
	local node = self.Nodes[key]
	if node then
		if baseAttachment <= #v.PotentialAttachments then
			if v.PotentialAttachments[baseAttachment] then
				node.ConnectedAttachment = AttachmentObject.new(baseAttachment, key, self.AttachmentNodeData, self)
			else
				node.ConnectedAttachment = nil
			end
		else
			warn(("index '%d' is not within the range of potential attachments"):format(baseAttachment))
		end
	end
end

function AttachmentsRoot:GetAttachmentNodeData()
	return self.AttachmentNodeData
end

function AttachmentsRoot:GetNodes()
	return self.Nodes
end

function AttachmentsRoot:GetNodeIDFromName(name: string)
	for k, attachmentNodeData in self.AttachmentNodeData do
		if attachmentNodeData.Name == name then
			return k
		end
	end
	return nil
end

function AttachmentsRoot:GetAttachmentFromNodeName(name: string)
	local nodeID = self:GetNodeIDFromName(name)
	if nodeID then
		local node = self:GetNodes()[nodeID]
		if node then
			return node.ConnectedAttachment
		end
	end
	return nil
end

function AttachmentsRoot.Serialize(value)
	local v = {}

	local function readObject(object, dict)
		for k, node in object:GetNodes() do
			k = tostring(k)
			local connectedAttachment = node.ConnectedAttachment
			if connectedAttachment then
				local v = {}
				dict[k] = {
					[1] = connectedAttachment:GetAttachmentIndex(),
					[2] = v,
				}
				readObject(connectedAttachment, v)
			end
		end
	end

	readObject(value, v)

	return v
end

function AttachmentsRoot.GetDisplayName(object, p: string)
	local displayName = p

	local function scan(object)
		local list = Table.keys(object:GetNodes())
		table.sort(list)
		for _, item in list do
			local connectedAttachment = object:GetNodes()[item].ConnectedAttachment
			if connectedAttachment then
				local attachmentData = connectedAttachment:GetAttachmentData()
				if attachmentData and attachmentData.CustomName then
					displayName = attachmentData.CustomName
				end
				scan(connectedAttachment)
			end
		end
	end

	scan(object)

	return displayName
end

function AttachmentsRoot:Deserialize(p)
	local copy = Table.deepCopy(p)

	local function convertIDToInteger(copy)
		local keys = Table.keys(copy)
		for _, key in keys do
			local entry = copy[key]
			copy[tonumber(key)] = entry
			copy[key] = nil
			convertIDToInteger(entry[2] or {})
		end
	end
	convertIDToInteger(copy)

	local function readNode(key, object, list)
		object:SetNodeAttachment(key, list[1])
		local node = object:GetNodes()[key]
		local connectedAttachment = node and node.ConnectedAttachment

		if not connectedAttachment then
			return
		end
		for k, list2 in list[2] or {} do
			readNode(k, connectedAttachment, list2)
		end
	end

	for k, list in copy do
		readNode(k, self, list)
	end
end

return AttachmentsRoot