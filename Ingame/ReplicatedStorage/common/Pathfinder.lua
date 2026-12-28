local PathfindingService = game:GetService("PathfindingService")

local Pathfinder = { NodesAreSetup = false }

local nodes
local currentPositions
local v
local v2
local v3
local list = {}
local dict = {}
local v4
local minCell, maxCell, minCell2, maxCell2

local count = 0
local list2 = {}
local list3 = {}
local list4 = {}
local dict2 = {}
local list5 = {}
local list6 = {}
local count2 = 0

local valuesByKey = {}
local count3 = 0
local nows = {}

local function toCell(x: number): number -- 4 equivalent calls inferred from this helper
	return math.floor(x / 16)
end

local function heapPush(p: number, value: number)
	count2 += 1
	local v = count2
	while v > 1 do
		local v5 = v // 2
		if list6[v5] <= value then
			break
		end
		list6[v], list5[v] = list6[v5], list5[v5]
		v = v5
	end
	list6[v] = value
	list5[v] = p
end

local function heapPop()
	local item, item2 = list5[1], list6[1]
	local item3, item4 = list5[count2], list6[count2]
	list5[count2], list6[count2] = nil, nil
	count2 -= 1
	if count2 > 0 then
		local v = 1
		while true do
			local v5 = v * 2
			if v5 > count2 then
				break
			end
			if v5 < count2 and list6[v5 + 1] < list6[v5] then
				v5 += 1
			end
			if item4 <= list6[v5] then
				break
			end
			list6[v], list5[v] = list6[v5], list5[v5]
			v = v5
		end
		list6[v] = item4
		list5[v] = item3
	end
	return item, item2
end

local function resetHeap() -- 2 equivalent calls inferred from this helper
	count2 = 0
	table.clear(list5)
	table.clear(list6)
end

function BuildNodes(instance)
	local neighbors = {}
	local neighborsById = {}
	local nodeLinksByIndex = {}
	local nodeLinkFitsByIndex = {}

	for _, folder in ipairs(instance:GetChildren()) do
		if folder:IsA("Folder") then
			local neighbor = {
				Id = folder:GetAttribute("NodeId"),
				Index = #neighbors + 1,
				Position = folder:GetAttribute("NodePosition"),
				Neighbors = {},
			}
			table.insert(neighbors, neighbor)
			neighborsById[neighbor.Id] = neighbor
			nodeLinksByIndex[neighbor.Index] = folder:GetAttribute("NodeLinks")
			nodeLinkFitsByIndex[neighbor.Index] = folder:GetAttribute("NodeLinkFit")
		end
	end

	local list7 = {}
	for _, v5 in (instance:GetAttribute("BodyClasses") or ""):split(",") do
		local name, width, height = v5:match("^(.+):([%d%.]+)x([%d%.]+)$")
		if name then
			table.insert(list7, { Name = name, Width = tonumber(width), Height = tonumber(height) })
		end
	end

	local positions = {}
	local list8 = {}
	local list9 = {}
	local list10 = {}
	local list11 = {}
	for k, neighbor in neighbors do
		positions[k] = neighbor.Position
		list8[k], list9[k], list10[k], list11[k] = {}, {}, {}, {}
	end

	for k, neighbor in neighbors do
		local parts = if nodeLinkFitsByIndex[k] then nodeLinkFitsByIndex[k]:split(",") else {}
		for i, v5 in ipairs(nodeLinksByIndex[k]:split(",")) do
			assert(v5 ~= "", ("Node '%s' has no neighbors"):format(neighbor.Id))
			local neighbor2 = neighborsById[v5]
			if not neighbor2 then
				warn(("Node '%s' links to missing node '%s'"):format(neighbor.Id, v5))
			elseif neighbor2 ~= neighbor and not list11[k][neighbor2.Index] then
				local index = neighbor2.Index
				local distance = (neighbor.Position - neighbor2.Position).Magnitude
				local number = tonumber(parts[i]) or math.huge
				list11[k][index], list11[index][k] = true, true
				table.insert(neighbor.Neighbors, neighbor2)
				table.insert(neighbor2.Neighbors, neighbor)
				table.insert(list8[k], index)
				table.insert(list9[k], distance)
				table.insert(list10[k], number)
				table.insert(list8[index], k)
				table.insert(list9[index], distance)
				table.insert(list10[index], number)
			end
		end
	end

	local byCell = {}
	minCell, maxCell, minCell2, maxCell2 = math.huge, -math.huge, math.huge, -math.huge
	for k, position in positions do
		local cell = toCell(position.X) -- inferred equivalent call
		local cell2 = toCell(position.Z) -- inferred equivalent call
		minCell, maxCell = math.min(minCell, cell), math.max(maxCell, cell)
		minCell2, maxCell2 = math.min(minCell2, cell2), math.max(maxCell2, cell2)
		byCell[cell] = byCell[cell] or {}
		byCell[cell][cell2] = byCell[cell][cell2] or {}
		table.insert(byCell[cell][cell2], k)
	end

	nodes = neighbors
	currentPositions = positions
	v = list8
	v2 = list9
	v4 = byCell
	v3 = list10
	list = list7
	table.clear(dict)
	count = 0
	table.clear(list2)
	table.clear(list3)
	table.clear(list4)
	table.clear(dict2)
	table.clear(valuesByKey)
	table.clear(nows)
	count3 = 0
	Pathfinder.NodesAreSetup = true
end

local function scanCell(items, vector, vector3, byNode, p, value)
	if not items then
		return p, value
	end
	for _, item in items do
		local node = nodes[item]
		if byNode == nil or not byNode[node] then
			local magnitude = ((vector - currentPositions[item]) * vector3).Magnitude
			if magnitude < p or magnitude == p and item < value then
				p = magnitude
				value = item
			end
		end
	end
	return p, value
end

function Pathfinder:FindNearestNode(vector, unusableNodes, value: number?)
	if not nodes or #nodes == 0 then
		return nil
	end
	local vector3 = Vector3.new(1, value or 1, 1)
	local cell = toCell(vector.X) -- inferred equivalent call
	local cell2 = toCell(vector.Z) -- inferred equivalent call

	local start = math.max(0, minCell - cell, cell - maxCell, minCell2 - cell2, cell2 - maxCell2)
	local limit = math.max(cell - minCell, maxCell - cell, cell2 - minCell2, maxCell2 - cell2)
	local v = math.huge
	local v5
	for i = start, limit do
		if v5 and v < (i - 1) * 16 then
			break
		end
		for j = math.max(cell - i, minCell), math.min(cell + i, maxCell) do
			local entry = v4[j]
			if entry then
				if j == cell - i or j == cell + i then
					for k = math.max(cell2 - i, minCell2), math.min(cell2 + i, maxCell2) do
						v, v5 = scanCell(entry[k], vector, vector3, unusableNodes, v, v5)
					end
				else
					v, v5 = scanCell(entry[cell2 - i], vector, vector3, unusableNodes, v, v5)

					v, v5 = scanCell(entry[cell2 + i], vector, vector3, unusableNodes, v, v5)
				end
			end
		end
	end
	return if v5 then nodes[v5] else nil
end

function Pathfinder:GetNodes()
	return nodes or {}
end

function Pathfinder:GetBodyClass(p: number, p2: number, name: string?)
	if #list == 0 then
		return 0, false
	end
	for i, item in list do
		if item.Name == name then
			return i - 1, false
		end
	end
	for i, item in list do
		if p <= item.Width and p2 <= item.Height then
			return i - 1, false
		end
	end
	return #list - 1, true
end

local function linkCost(key: number, key2: number, p: number) -- 2 equivalent calls inferred from this helper
	local entry = v2[key][key2]
	if p == 0 then
		return entry
	end
	local entry2 = v3[key][key2]
	if entry2 < p then
		return nil
	end
	return if entry2 == p and p < #list - 1 then entry * 1.5 else entry
end

local function getUnusableNodes(key: number)
	if key == 0 then
		return nil
	end
	local v = dict[key]
	if not v then
		v = {}
		for k, node in nodes do
			local found = false
			for _, v5 in v3[k] do
				if v5 >= key then
					found = true
					break
				end
			end
			if not found then
				v[node] = true
			end
		end
		dict[key] = v
	end
	return v
end

function Pathfinder:NodeFits(key, p: number): boolean
	local unusableNodes = nodes and getUnusableNodes(p)
	return not (unusableNodes and unusableNodes[key])
end

function Pathfinder:GetUnfitNodes(p: number)
	return if nodes then getUnusableNodes(p) else nil
end

function Pathfinder:UseRoblox(p, p2, agentParameters)
	local agentParameters2 = {
		AgentRadius = 1,
		AgentHeight = 5,
		AgentCanJump = true,
		AgentCanClimb = true,
		WaypointSpacing = 4,
	}
	if agentParameters then
		for k, agentParameter in agentParameters do
			agentParameters2[k] = agentParameter
		end
	end

	local path = PathfindingService:CreatePath(agentParameters2)

	local success = pcall(function()
		path:ComputeAsync(p, p2)
	end)

	if success and path.Status == Enum.PathStatus.Success then
		local waypoints = path:GetWaypoints()
		local positions = {}
		local result = {}

		for k, waypoint in waypoints do
			table.insert(positions, waypoint.Position)
			if waypoint.Action == Enum.PathWaypointAction.Jump then
				result[k] = true
			end
		end

		return positions, result
	end

	return nil
end

local function searchPath(index: number, index2: number, value: number, callback): boolean
	count += 1
	resetHeap() -- inferred equivalent call
	local currentPosition = currentPositions[index2]

	list2[index], list3[index], list4[index] = count, 0, nil
	heapPush(index, (currentPositions[index] - currentPosition).Magnitude)

	while count2 > 0 do
		local result = heapPop()
		if dict2[result] ~= count then
			if result == index2 then
				return true
			end
			dict2[result] = count

			local item = list3[result]
			for k, v5 in v[result] do
				local v6 = dict2[v5] ~= count and linkCost(result, k, value) -- inferred equivalent call
				if v6 then
					if callback then
						v6 *= callback(nodes[v5])
					end
					local sum = item + v6
					if list2[v5] ~= count or sum < list3[v5] then
						list2[v5] = count
						list3[v5] = sum
						list4[v5] = result

						heapPush(v5, sum + (currentPositions[v5] - currentPosition).Magnitude)
					end
				end
			end
		end
	end
	return false
end

local function buildRouteMap(index: number, value: number)
	resetHeap() -- inferred equivalent call
	local distances = { [index] = 0 }
	local nextHop = {}
	heapPush(index, 0)
	while count2 > 0 do
		local v5, v6 = heapPop()
		if v6 <= distances[v5] then
			for k, v7 in v[v5] do
				local linkCost2 = linkCost(v5, k, value) -- inferred equivalent call
				if linkCost2 then
					local distance = v6 + linkCost2
					local distance2 = distances[v7]
					if distance2 == nil or distance < distance2 then
						distances[v7] = distance
						nextHop[v7] = v5
						heapPush(v7, distance)
					end
				end
			end
		end
	end
	return { Distances = distances, NextHop = nextHop, LastUsed = 0 }
end

local function getRouteMap(index: number, value: number)
	local now = os.clock()

	local index2 = index + value * #nodes
	local v = valuesByKey[index2]
	if not v then
		local now2 = nows[index2]
		nows[index2] = now

		if not now2 or now - now2 > 2 then
			return nil
		end
		if count3 >= 32 then
			local foundKey
			local lastUsed = math.huge
			for k, value2 in valuesByKey do
				if lastUsed > value2.LastUsed then
					foundKey = k
					lastUsed = value2.LastUsed
				end
			end
			valuesByKey[foundKey] = nil
			count3 -= 1
		end
		v = buildRouteMap(index, value)
		valuesByKey[index2] = v
		count3 += 1
	end
	v.LastUsed = now
	return v
end

local function resolveNode(p, p2, value, unusableNodes) -- 2 equivalent calls inferred from this helper
	if p and nodes[p.Index] == p and (not unusableNodes or not unusableNodes[p]) then
		return p
	end
	return Pathfinder:FindNearestNode(if p then p.Position else p2, unusableNodes, value)
end

function Pathfinder:FindPath(p, p2, p3, p4, value: number?, callback)
	if not nodes or #nodes == 0 then
		return {}, {}
	end
	value = math.clamp(value or 0, 0, math.max(#list - 1, 0))
	local unusableNodes = getUnusableNodes(value)
	p3 = resolveNode(p3, p, 1.15, unusableNodes) -- inferred equivalent call
	p4 = resolveNode(p4, p2, 1.25, unusableNodes) -- inferred equivalent call
	if not p3 or not p4 then
		return {}, {}
	end
	local index, index2 = p3.Index, p4.Index

	local result = {}
	local result2 = {}

	local routeMap = if callback then nil else getRouteMap(index2, value)
	if routeMap then
		if routeMap.Distances[index] == nil then
			return result, result2
		end
		local currentIndex = index
		while currentIndex do
			table.insert(result, currentPositions[currentIndex])
			table.insert(result2, nodes[currentIndex])
			currentIndex = routeMap.NextHop[currentIndex]
		end
		return result, result2
	end

	if not searchPath(index, index2, value, callback) then
		return result, result2
	end

	local currentIndex = index2
	while currentIndex do
		table.insert(result, currentPositions[currentIndex])
		table.insert(result2, nodes[currentIndex])
		currentIndex = if currentIndex ~= index then list4[currentIndex] else nil
	end
	local len = #result
	for i = 1, len // 2 do
		local index3 = len - i + 1
		result[i], result[index3] = result[index3], result[i]
		result2[i], result2[index3] = result2[index3], result2[i]
	end
	return result, result2
end

function Pathfinder:Init(instance)
	BuildNodes(instance)
end

return Pathfinder