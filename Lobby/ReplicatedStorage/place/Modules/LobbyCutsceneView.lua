local LobbyCutsceneView = {}

local dict = {}
local v, v2

local function viewpoints()
	if v then
		return v
	end
	v, v2 = {}, {}
	local lobbyCutsceneView = Instance.new("Folder")
	lobbyCutsceneView.Name = "LobbyCutsceneView"

	for i = -1380, 20, 200 do
		for _, z in { -20, 200 } do
			local viewpoint = Instance.new("Part")
			viewpoint.Name = "Viewpoint"
			viewpoint.Size = Vector3.one
			viewpoint.Position = Vector3.new(i, 70, z)
			viewpoint.Anchored, viewpoint.Transparency = true, 1
			viewpoint.CanCollide = false
			viewpoint.CanTouch = false
			viewpoint.CanQuery = false
			viewpoint.Parent = lobbyCutsceneView
			table.insert(if i <= -380 then v else v2, viewpoint)
		end
	end
	lobbyCutsceneView.Parent = workspace
	return v
end

local function parts(instance)
	local count = 0
	for _, part in instance:GetDescendants() do
		if part:IsA("BasePart") then
			count += 1
		end
	end
	return count
end

function LobbyCutsceneView.PublishArrival(instance)
	instance:SetAttribute("LobbyArrivalParts", parts(instance))
end

function LobbyCutsceneView.Publish(data)
	data.runway:SetAttribute("LobbyRunwayItems", #data.runway:GetDescendants())
	for _, instance in { data.runway, data.exterior, data.centerRoom } do
		LobbyCutsceneView.PublishArrival(instance)
	end
end

function LobbyCutsceneView.ArrivalScene()
	local map = workspace:FindFirstChild("Map")
	local christmas2026Decor = workspace:FindFirstChild("Christmas2026Decor")
	if not map or not christmas2026Decor then
		return nil
	end
	local children = { christmas2026Decor }
	for _, childName in { "runway", "exterior", "centerRoom" } do
		local child = map:FindFirstChild(childName)
		if not child then
			return nil
		end
		table.insert(children, child)
	end
	if workspace.StreamingEnabled then
		for _, child in children do
			local lobbyArrivalParts = child:GetAttribute("LobbyArrivalParts")
			if not lobbyArrivalParts or parts(child) < lobbyArrivalParts then
				return nil
			end
		end
	end
	return children
end

function LobbyCutsceneView.Show(object, value: string?)
	if not workspace.StreamingEnabled then
		return
	end
	value = value or "Departure"
	if not dict[object] then
		dict[object] = {}
		local viewpoints2 = viewpoints()
		for _, viewpoint in viewpoints2 do
			object:AddReplicationFocus(viewpoint)
		end
	end
	if value == "Arrival" and not dict[object][value] then
		for _, v in v2 do
			object:AddReplicationFocus(v)
		end
	end
	local v = {}
	dict[object][value] = v
	task.delay(45, function()
		if dict[object] and dict[object][value] == v then
			LobbyCutsceneView.Hide(object, value)
		end
	end)
end

function LobbyCutsceneView.Hide(object, value: string?)
	local entry = dict[object]
	if not entry then
		return
	end
	if value == "Arrival" and entry[value] and object.Parent then
		for _, v in v2 do
			object:RemoveReplicationFocus(v)
		end
	end
	entry[value or "Departure"] = nil
	if next(entry) then
		return
	end
	dict[object] = nil
	if object.Parent then
		local viewpoints2 = viewpoints()
		for _, viewpoint in viewpoints2 do
			object:RemoveReplicationFocus(viewpoint)
		end
	end
end

function LobbyCutsceneView.WaitLoaded(seconds): boolean
	local endTime = os.clock() + seconds
	local map = workspace:FindFirstChild("Map")
	while workspace.StreamingEnabled do
		local runway = map and map:FindFirstChild("runway")
		local lobbyRunwayItems = runway and runway:GetAttribute("LobbyRunwayItems")
		if lobbyRunwayItems and #runway:GetDescendants() >= lobbyRunwayItems * 0.98 then
			return true
		elseif os.clock() >= endTime then
			return false
		end
		task.wait(0.2)
	end
	return true
end

return LobbyCutsceneView