local MountResolver = {}

local function copy(items)
	if type(items) ~= "table" then
		return items
	end
	local result = {}
	for k, item in items do
		result[k] = copy(item)
	end
	return result
end

local function equal(a, b): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, value in a do
		if not equal(value, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

function MountResolver.Resolve(object, options, rootMounts, callback)
	local state = { Entries = {}, Removed = {}, RootMounts = table.clone(rootMounts), ExpandedMounts = {} }

	for _, option in options or {} do
		if option.RequiresMount == false and not option.RuntimeDisabled then
			state.RootMounts[option.Name] = true
		end
	end
	local parents = {}
	local list = {}
	local function enqueue(object, parent, p, depth)
		local nodeIDs = {}
		for nodeID, node in object:GetNodes() do
			if node.ConnectedAttachment then
				table.insert(nodeIDs, nodeID)
			end
		end
		table.sort(nodeIDs)
		for _, nodeID in nodeIDs do
			local node = object:GetNodes()[nodeID]
			local clone = table.clone(p)
			table.insert(clone, tostring(nodeID))
			table.insert(list, {
				NodeID = nodeID,
				Node = node,
				Object = node.ConnectedAttachment,
				Parent = parent,
				Path = clone,
				Depth = depth,
			})
		end
	end
	enqueue(object, nil, {}, 0)
	while #list > 0 do
		local flag = false
		local list2 = {}
		local parents2 = list
		list = {}
		for _, parent in parents2 do
			local option = options and options[parent.NodeID]
			local attachmentData = option and parent.Object:GetAttachmentData()
			if not attachmentData or parent.Depth > 50 then
				table.insert(state.Removed, parent)
			else
				parent.Metadata = parent.Metadata or callback(attachmentData)
				local metadata = parent.Metadata
				local mount

				if parent.Parent then
					mount = parent.Parent.Metadata.ChildMounts[option.Name]
				else
					mount = state.RootMounts[option.Name]
					if option.RuntimeDisabled and not state.ExpandedMounts[option.Name] then
						mount = false
					elseif option.RequiresMount == false or not metadata.RequiresMount then
						mount = true
					end
				end
				if mount then
					parent.Name = option.Name
					parent.Data = attachmentData
					parent.Provider = if not parent.Parent then parents[option.Name] else nil
					table.insert(state.Entries, parent)
					for k in metadata.RootMounts do
						state.RootMounts[k] = true
						state.ExpandedMounts[k] = true
						parents[k] = parent
					end
					enqueue(parent.Object, parent, parent.Path, parent.Depth + 1)
					flag = true
				else
					table.insert(list2, parent)
				end
			end
		end
		for _, item in list do
			table.insert(list2, item)
		end
		list = list2
		if not flag then
			for _, item in list do
				table.insert(state.Removed, item)
			end

			break
		end
	end

	local dict = {}
	for _, entry in state.Entries do
		dict[entry] = {}
		if entry.Parent then
			dict[entry][entry.Parent] = true
		end
		if entry.Provider then
			dict[entry][entry.Provider] = true
		end
	end
	local function dependsOn(p, entry): boolean
		local keys = { p }
		local set = {}
		while #keys > 0 do
			local v = table.remove(keys)
			if v == entry then
				return true
			end
			if not set[v] then
				set[v] = true
				for key in dict[v] do
					table.insert(keys, key)
				end
			end
		end
		return false
	end
	for _, entry in state.Entries do
		local parent = not entry.Parent and parents[entry.Name]
		if parent and not dependsOn(parent, entry) then
			dict[entry][parent] = true
		end
	end
	local entries = {}
	local entrySet = {}
	while #entries < #state.Entries do
		local flag = false
		for _, entry in state.Entries do
			if entrySet[entry] then
				continue
			end
			local flag2 = true
			for k in dict[entry] do
				if not entrySet[k] then
					flag2 = false
					break
				end
			end
			if flag2 then
				entrySet[entry] = true
				table.insert(entries, entry)
				flag = true
			end
		end
		assert(flag, "Cyclic validated mount dependencies")
	end
	state.Entries = entries
	return state
end

function MountResolver.Apply(p)
	for _, v in p.Removed do
		if v.Node.ConnectedAttachment == v.Object then
			v.Node.ConnectedAttachment = nil
		end
	end
end

function MountResolver.UpdateSavedLoadout(p, key, p2, items): boolean
	local weaponMods = p.Loadout and p.Loadout.WeaponMods
	if not weaponMods or not equal(weaponMods[key], p2) or equal(p2, items) then
		return false
	end
	weaponMods[key] = copy(items)
	return true
end

return MountResolver