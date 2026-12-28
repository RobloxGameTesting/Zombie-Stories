local Pathfinder = {}

local list
local lastInstance
local nodeVerticalWeight = 1

local function BuildNodes(instance): boolean
	if lastInstance == instance then
		return true
	end

	local children = instance:GetChildren()
	local nodeCount = instance:GetAttribute("NodeCount")
	if nodeCount and nodeCount > #children then
		return false
	end
	local list2 = {}
	local neighbors = {}

	for _, folder in ipairs(children) do
		if folder:IsA("Folder") then
			local nodeId = folder:GetAttribute("NodeId")
			local nodePosition = folder:GetAttribute("NodePosition")
			if nodeCount and (not nodeId or not nodePosition or not folder:GetAttribute("NodeLinks")) then
				return false
			end
			local v = {
				Position = nodePosition,
				ReachRadius = folder:GetAttribute("ReachRadius"),
				Neighbors = {},
				F = 0,
				G = 0,
				H = 0,
				Parent = nil,
			}
			table.insert(list2, v)
			neighbors[nodeId] = v
		end
	end

	for _, folder in ipairs(children) do
		if folder:IsA("Folder") then
			local parts = folder:GetAttribute("NodeLinks"):split(",")
			local neighbor = neighbors[folder:GetAttribute("NodeId")]
			for _, part in ipairs(parts) do
				local neighbor2 = neighbors[part]
				assert(part ~= "", ("Node '%s' has no neighbors"):format(folder:GetAttribute("NodeId")))
				if not neighbor2 and nodeCount then
					return false
				end
				if not table.find(neighbor.Neighbors, neighbor2) then
					table.insert(neighbor.Neighbors, neighbor2)
					table.insert(neighbor2.Neighbors, neighbor)
				end
			end
		end
	end

	list = list2
	nodeVerticalWeight = instance:GetAttribute("NodeVerticalWeight") or 1
	lastInstance = instance
	return true
end

function Pathfinder:ReachedNode(p, p2): boolean
	local difference = p - p2.Position
	return difference.Magnitude <= 3.5
		and (not p2.ReachRadius or Vector3.new(difference.X, 0, difference.Z).Magnitude <= p2.ReachRadius)
end

function Pathfinder:FindNearestNode(p, dict)
	local minMagnitude = math.huge
	local nearestNode
	for _, item in ipairs(list) do
		if dict == nil or not dict[item] then
			local vector = p - item.Position
			local magnitude = Vector3.new(vector.X, vector.Y * nodeVerticalWeight, vector.Z).Magnitude
			if magnitude < minMagnitude then
				minMagnitude = magnitude
				nearestNode = item
			end
		end
	end
	return nearestNode
end

function Pathfinder:FindPath(p, p2, key, p3)
	local positions = {}
	local found = false

	key = key or Pathfinder:FindNearestNode(p)
	p3 = p3 or Pathfinder:FindNearestNode(p2)

	local neighborSet = { [key] = true }
	local lowestFNodeSet = {}

	local function FindLowestFNode() -- 1 equivalent call inferred from this helper
		local f = math.huge
		local lowestFNode
		for k in pairs(neighborSet) do
			if f > k.F then
				f = k.F
				lowestFNode = k
			end
		end
		return lowestFNode
	end

	while next(neighborSet) do
		local lowestFNode = FindLowestFNode() -- inferred equivalent call
		neighborSet[lowestFNode] = nil
		lowestFNodeSet[lowestFNode] = true

		if lowestFNode == p3 then
			found = true
			break
		end

		for _, neighbor in ipairs(lowestFNode.Neighbors) do
			if not lowestFNodeSet[neighbor] then
				local g = lowestFNode.G + (neighbor.Position - lowestFNode.Position).Magnitude
				if not neighborSet[neighbor] or g < neighbor.G then
					neighborSet[neighbor] = true
					neighbor.Parent = lowestFNode
					neighbor.G = g
					neighbor.H = (neighbor.Position - p3.Position).Magnitude
					neighbor.F = g + neighbor.H
				end
			end
		end
	end

	local result = {}
	if found then
		local v = p3
		while v do
			table.insert(positions, 1, v.Position)
			table.insert(result, 1, v)
			v = v.Parent
		end
	end

	local function ResetNodeDictionary(set) -- 2 equivalent calls inferred from this helper
		for k in pairs(set) do
			k.F = 0
			k.G = 0
			k.H = 0
			k.Parent = nil
		end
	end

	ResetNodeDictionary(neighborSet) -- inferred equivalent call
	ResetNodeDictionary(lowestFNodeSet) -- inferred equivalent call

	if found ~= nil then
		return positions, result
	end
	return nil
end

function Pathfinder:Init(instance)
	return BuildNodes(instance)
end

return Pathfinder