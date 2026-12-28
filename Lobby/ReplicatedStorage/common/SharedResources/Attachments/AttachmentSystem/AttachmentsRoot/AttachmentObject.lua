local AttachmentObject = {}
AttachmentObject.__index = AttachmentObject

function AttachmentObject.new(attachmentIndex: number, nodeID: number, attachmentNodeData, parent)
	local self = {
		AttachmentIndex = attachmentIndex,
		Nodes = {},
	}

	self.AttachmentNodeData = attachmentNodeData
	self.NodeID = nodeID
	self.Parent = parent

	setmetatable(self, AttachmentObject)
	return self
end

function AttachmentObject:AddNode(nodeID: number)
	self.Nodes[nodeID] = { ConnectedAttachment = nil }
end

function AttachmentObject:RemoveNode(nodeID: number)
	self.Nodes[nodeID] = nil
end

function AttachmentObject:SetNodeAttachment(nodeID: number, attachmentIndex: number)
	local attachmentNodeData = self:GetAttachmentNodeData()
	local v = attachmentNodeData and attachmentNodeData[nodeID]

	if not v then
		self:RemoveNode(nodeID)
		warn(("[AttachmentObject] Node '%s' no longer exists on this weapon; unequipping its attachment."):format(tostring(nodeID)))
		return
	end
	local node = self.Nodes[nodeID]
	if not node then
		self:AddNode(nodeID)
		node = self.Nodes[nodeID]
	end
	if attachmentIndex <= #v.PotentialAttachments then
		if v.PotentialAttachments[attachmentIndex] then
			node.ConnectedAttachment = AttachmentObject.new(attachmentIndex, nodeID, self.AttachmentNodeData, self)
		else
			node.ConnectedAttachment = nil
		end
	else
		warn(("index '%d' is not within the range of potential attachments"):format(attachmentIndex))
	end
end

function AttachmentObject:GetAttachmentIndex()
	return self.AttachmentIndex
end

function AttachmentObject:GetNodes()
	return self.Nodes
end

function AttachmentObject:GetNodeIDFromName(name: string)
	for k, attachmentNodeData in self.AttachmentNodeData do
		if attachmentNodeData.Name == name then
			return k
		end
	end
	return nil
end

function AttachmentObject:GetAttachmentFromNodeName(name: string)
	local nodeID = self:GetNodeIDFromName(name)
	if nodeID then
		local node = self:GetNodes()[nodeID]
		if node then
			return node.ConnectedAttachment
		end
	end
	return nil
end

function AttachmentObject:GetAttachmentNodeData()
	return self.AttachmentNodeData
end

function AttachmentObject:GetNodeID()
	return self.NodeID
end

function AttachmentObject:GetAttachmentData(_, _, _)
	local attachmentNodeData = self.AttachmentNodeData and self.AttachmentNodeData[self:GetNodeID()]
	if not attachmentNodeData then
		return nil
	end
	return attachmentNodeData.PotentialAttachments[self:GetAttachmentIndex()]
end

return AttachmentObject