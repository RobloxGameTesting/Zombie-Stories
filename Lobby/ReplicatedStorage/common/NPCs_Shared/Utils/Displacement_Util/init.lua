local Octree = require(script:WaitForChild("Octree"))
local octree = Octree.new()
local count = -32768
local dict = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local npcs_WalkableSpace = ReplicatedStorage:FindFirstChild("chapter")
	and ReplicatedStorage.chapter:FindFirstChild("NPCs_WalkableSpace")
	or ReplicatedStorage:FindFirstChild("arc") and ReplicatedStorage.arc:FindFirstChild("NPCs_WalkableSpace")
	or ReplicatedStorage:FindFirstChild("place") and ReplicatedStorage.place:FindFirstChild("NPCs_WalkableSpace")
local children = npcs_WalkableSpace:GetChildren()
table.sort(children, function(a, b)
	return a.Name < b.Name
end)

for _, part in children do
	if part:IsA("BasePart") then
		local vector = -part.Size / 2
		local halfSize = part.Size / 2

		local function createNode(vector3: Vector3) -- 1 equivalent call inferred from this helper
			count += 1
			local worldPoint = part.CFrame:PointToWorldSpace(vector3)

			octree:CreateNode(worldPoint, tostring(count))
			dict[tostring(count)] = worldPoint
		end

		for i = vector.X, halfSize.X, 326 do
			for j = vector.Y, halfSize.Y, 326 do
				for k = vector.Z, halfSize.Z, 326 do
					createNode(Vector3.new(i, j, k)) -- inferred equivalent call
				end
			end
		end
	end
end

if count > 32767 then
	error("too many uids")
end

local list = {}
for _ = 1, 50 do
	count += 1
	table.insert(list, tostring(count))
end
local dict2 = {}

if game:GetService("RunService"):IsServer() then
	local function PlayerAdded(player)
		local v = table.remove(list, 1)
		if v then
			dict[v] = player
			dict2[player.Name] = v
			print(player.Name .. " assigned UID " .. v)
		else
			print("No available UIDs for " .. player.Name)
		end
	end

	local function PlayerRemoving(player)
		local entry = dict2[player]
		if entry then
			dict[entry] = nil
			dict2[player.Name] = nil
			table.insert(list, entry)
			print(player.Name .. " removed, freeing UID " .. entry)
		end
	end

	for _, _ in game.Players:GetPlayers() do
	end
end

local DisplacementUtil = {}

function DisplacementUtil:GetClosestNode(vector3: Vector3)
	local kNearestNeighborsSearch = octree:KNearestNeighborsSearch(vector3, 1, 326)
	if kNearestNeighborsSearch and kNearestNeighborsSearch[1] then
		local difference = dict[kNearestNeighborsSearch[1]] - vector3
		return kNearestNeighborsSearch[1], difference
	end
end

function DisplacementUtil:GetPlayerDisplacement(player, vector3: Vector3)
	if not player then return Vector3.zero end

	local entry = dict2[player.Name]

	if not entry then return Vector3.zero end

	if not player.Character or not player.Character.Parent or not player.Character.PrimaryPart then
		return Vector3.zero
	end

	local position = player.Character.PrimaryPart.Position

	return position - vector3, entry
end

function DisplacementUtil:GetNodePos(p: string)
	if dict[tostring(p)] == nil then
		return nil
	elseif typeof(dict[tostring(p)]) == "Vector3" then
		return dict[tostring(p)]
	end
	return dict[tostring(p)].Character.PrimaryPart.Position, dict[tostring(p)].Character.PrimaryPart
end

return DisplacementUtil