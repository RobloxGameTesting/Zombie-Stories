local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Ignore = Workspace:WaitForChild("Ignore")
local remotes = ReplicatedStorage.common:WaitForChild("Remotes")
local common = ReplicatedStorage.common
local CurrentCamera = Workspace.CurrentCamera
local Controllers = script.Parent.Parent:WaitForChild("Controllers")

local v
local function playerController() -- 2 equivalent calls inferred from this helper
	v = v or require(Controllers:WaitForChild("LocalPlayerController"))
	return v
end
local CameraController
local function getCameraController() -- 3 equivalent calls inferred from this helper
	if not CameraController then
		CameraController = require(Controllers:WaitForChild("CameraController"))
	end
	return CameraController
end

local random = Random.new(os.clock())
local LocalPlayer = Players.LocalPlayer
local _mouse = LocalPlayer:GetMouse()
local clone = {}
local clone2 = {}
local clone3 = {}
local characters = {}

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
raycastParams.FilterDescendantsInstances = clone
raycastParams.IgnoreWater = true

local raycastParams2 = RaycastParams.new()
raycastParams2.FilterType = Enum.RaycastFilterType.Blacklist
raycastParams2.FilterDescendantsInstances = clone2
raycastParams2.IgnoreWater = true
raycastParams2.RespectCanCollide = true

local raycastParams3 = RaycastParams.new()
raycastParams3.FilterType = Enum.RaycastFilterType.Blacklist
raycastParams3.FilterDescendantsInstances = clone3
raycastParams3.IgnoreWater = true
raycastParams3.RespectCanCollide = true

local RaycastUtil = {}

function RaycastUtil.GetRaycastParams(_): RaycastParams
	return raycastParams
end

function RaycastUtil.GetAltRaycastParams(_): RaycastParams
	return raycastParams2
end

function RaycastUtil.GetCollisionRaycastParams(_): RaycastParams
	return raycastParams3
end

function RaycastUtil.GetAltFilter()
	return raycastParams2.FilterDescendantsInstances
end

function RaycastUtil.GetCenterDirection()
	local cframe = CurrentCamera.CFrame
	CurrentCamera.CFrame = getCameraController().AimCFrame -- inferred equivalent call

	local vector2 = Vector2.new(CurrentCamera.ViewportSize.X / 2, CurrentCamera.ViewportSize.Y / 2)
	local ray = CurrentCamera:ViewportPointToRay(vector2.X, vector2.Y)

	CurrentCamera.CFrame = cframe
	return ray.Direction
end

function RaycastUtil.CustomRayDirection(origin: Vector3, direction: Vector3, flag: boolean?)
	local raycastResult = workspace:Raycast(origin, direction, if flag then raycastParams2 else raycastParams)

	if raycastResult then
		return raycastResult
	end
	return { Position = origin + direction }
end

function RaycastUtil.CustomRay(origin: Vector3, vector3: Vector3, flag: boolean?)
	local direction = vector3 - origin

	local raycastResult = workspace:Raycast(origin, direction, if flag then raycastParams2 else raycastParams)

	if raycastResult then
		return raycastResult
	end
	return { Position = origin + direction }
end

function RaycastUtil.CollisionRayDirection(origin: Vector3, direction: Vector3)
	local raycastResult = workspace:Raycast(origin, direction, raycastParams3)
	if raycastResult then
		return raycastResult
	end
	return { Position = origin + direction }
end

function RaycastUtil.CollisionRay(origin: Vector3, vector3: Vector3)
	local direction = vector3 - origin
	local raycastResult = workspace:Raycast(origin, direction, raycastParams3)
	if raycastResult then
		return raycastResult
	end
	return { Position = origin + direction }
end

function RaycastUtil.CastBaseRay(flag: boolean?)
	local vector2 = Vector2.new(workspace.CurrentCamera.ViewportSize.X / 2, workspace.CurrentCamera.ViewportSize.Y / 2)
	local ray = CurrentCamera:ViewportPointToRay(vector2.X, vector2.Y)

	local direction = ray.Direction * 50

	local raycastResult = workspace:Raycast(
		CurrentCamera.CFrame.Position,
		direction,
		if flag then raycastParams2 else raycastParams
	)

	if raycastResult then
		return raycastResult
	end
	return { Position = CurrentCamera.CFrame.Position + direction }
end

function RaycastUtil.CastNoneRay()
	local cframe = CurrentCamera.CFrame
	local aimCFrame = getCameraController().AimCFrame -- inferred equivalent call
	CurrentCamera.CFrame = aimCFrame

	local vector2 = Vector2.new(CurrentCamera.ViewportSize.X / 2, CurrentCamera.ViewportSize.Y / 2)
	local ray = CurrentCamera:ViewportPointToRay(vector2.X, vector2.Y)

	CurrentCamera.CFrame = cframe

	local v = ray.Direction * 50
	return { Position = aimCFrame.Position + v }
end

local function getAimRay(vector3: Vector3?)
	local cframe = CurrentCamera.CFrame
	local aimCFrame = getCameraController().AimCFrame -- inferred equivalent call
	CurrentCamera.CFrame = aimCFrame

	local vector2 = Vector2.new(CurrentCamera.ViewportSize.X / 2, CurrentCamera.ViewportSize.Y / 2)
	local ray = CurrentCamera:ViewportPointToRay(vector2.X, vector2.Y)

	local direction = ray.Direction

	if vector3 and vector3.Magnitude > 0.0001 then
		local sum = direction + aimCFrame.RightVector.Unit * vector3.X
		direction = sum + aimCFrame.UpVector.Unit * vector3.Y
	end

	CurrentCamera.CFrame = cframe
	return aimCFrame, direction
end

local raycastParams4 = RaycastParams.new()
raycastParams4.FilterType = Enum.RaycastFilterType.Exclude
raycastParams4.IgnoreWater = true

local function characterOf(instance)
	local zombies = Workspace:FindFirstChild("Zombies")
	local model = instance:FindFirstAncestorWhichIsA("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") or model.Parent == zombies then
			return model
		end
		model = model:FindFirstAncestorWhichIsA("Model")
	end
	return nil
end

local function castShot(origin: Vector3, direction: Vector3)
	local playerController2 = playerController() -- inferred equivalent call
	local head = playerController2.head
	if not playerController2.ThirdPerson or not head or not head.Parent then
		local raycastResult = workspace:Raycast(origin, direction, raycastParams)
		return
			raycastResult,
			origin + direction,
			false,
			if raycastResult then raycastResult.Position else origin + direction
	end

	local magnitude = direction.Magnitude
	local ratio = direction / magnitude
	local dot = math.clamp((head.Position - origin):Dot(ratio), 0, magnitude)
	local origin2 = origin + ratio * dot
	local raycastResult = workspace:Raycast(origin2, ratio * (magnitude - dot), raycastParams)
	local v = if raycastResult then raycastResult.Position else origin + direction
	local direction2 = v - head.Position
	if direction2.Magnitude < 0.01 then
		return raycastResult, origin + direction, false, v
	end

	local clone = table.clone(raycastParams.FilterDescendantsInstances)
	local zombies = Workspace:FindFirstChild("Zombies")
	if zombies then
		table.insert(clone, zombies)
	end
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(clone, player.Character)
		end
	end
	raycastParams4.FilterDescendantsInstances = clone

	local raycastResult2
	for _ = 1, 4 do
		raycastResult2 = workspace:Raycast(head.Position, direction2, raycastParams4)
		local v2 = raycastResult2 and characterOf(raycastResult2.Instance)
		if not v2 then
			break
		end
		raycastParams4:AddToFilter(v2)
		raycastResult2 = nil
	end

	if raycastResult2 and direction2.Magnitude - (raycastResult2.Position - head.Position).Magnitude > 1 then
		return raycastResult2, raycastResult2.Position, true, v
	end
	return raycastResult, origin + direction, false, v
end

function RaycastUtil.CastRay(p, filterDescendantsInstances, vector3: Vector3?)
	local aimRay, direction = getAimRay(vector3)

	local max = math.rad(p.Inaccuracy / 6)
	local vector3_2 = Vector3.new(rand(max), rand(max), rand(max))
	local direction2 = (direction + vector3_2) * 5000

	if filterDescendantsInstances then
		local filterDescendantsInstances2 = {}
		for _, filterDescendantsInstance in clone do
			table.insert(filterDescendantsInstances2, filterDescendantsInstance)
		end
		for _, filterDescendantsInstance in filterDescendantsInstances do
			table.insert(filterDescendantsInstances2, filterDescendantsInstance)
		end
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances2
	end
	local v, position = castShot(aimRay.Position, direction2)
	raycastParams.FilterDescendantsInstances = clone

	if v then
		return v
	end
	return { Position = position }
end

function RaycastUtil.GetShotPoint(vector3: Vector3?, p: number)
	local aimRay, direction = getAimRay(vector3)
	local v, v2 = castShot(aimRay.Position, direction.Unit * p)
	return if v then v.Position else v2
end

function RaycastUtil.GetShotObstruction(vector3: Vector3?)
	local playerController2 = playerController() -- inferred equivalent call
	if not playerController2.ThirdPerson or not playerController2.head then
		return nil, nil
	end
	local aimRay, direction = getAimRay(vector3)
	local v, _, v2, v3 = castShot(aimRay.Position, direction.Unit * 5000)
	if v2 and v then
		return v.Position, v3
	end
	return nil, nil
end

function RaycastUtil.StandardCast(origin, direction, filterDescendantsInstances): RaycastResult?
	if filterDescendantsInstances then
		local filterDescendantsInstances2 = {}
		for _, filterDescendantsInstance in clone do
			table.insert(filterDescendantsInstances2, filterDescendantsInstance)
		end
		for _, filterDescendantsInstance in filterDescendantsInstances do
			table.insert(filterDescendantsInstances2, filterDescendantsInstance)
		end
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances2
	end
	local raycastResult = workspace:Raycast(origin, direction, raycastParams)
	raycastParams.FilterDescendantsInstances = clone
	return raycastResult
end

function rand(max): number
	return random:NextNumber(-max, max)
end

local valuesByKey = {}
local list = {}
local sequence = 0

local set = {}
local connections = {}
local byPlayer = {}

local fn

local debounce = false
local function requestRefresh() -- 8 equivalent calls inferred from this helper
	if debounce then
		return
	end

	debounce = true
	task.defer(function()
		debounce = false
		if fn then
			fn()
		end
	end)
end

local function rebuildFriendlyResolverOrder()
	list = {}
	for _, value in pairs(valuesByKey) do
		table.insert(list, value)
	end

	table.sort(list, function(a, b): boolean
		if a.priority == b.priority then
			return a.sequence < b.sequence
		end
		return a.priority > b.priority
	end)
end

local function evaluateFriendlyResolvers(localPlayer, player)
	for _, item in ipairs(list) do
		local success, result = pcall(item.fn, localPlayer, player)
		if success and result ~= nil then
			return result
		end
	end
end

local function playersAreFriendly(localPlayer, player) -- 1 equivalent call inferred from this helper
	if not localPlayer or not player then
		return true
	end

	local friendlyResolvers = evaluateFriendlyResolvers(localPlayer, player)
	if friendlyResolvers ~= nil then
		return friendlyResolvers
	end

	return player.TeamColor == localPlayer.TeamColor
end

local function attachAttributeTracker(player, attributeName: string)
	byPlayer[player] = byPlayer[player] or {}

	if byPlayer[player][attributeName] then
		byPlayer[player][attributeName]:Disconnect()
	end

	byPlayer[player][attributeName] = player:GetAttributeChangedSignal(attributeName):Connect(requestRefresh)
end

local function detachAttributeTracker(player, key: string) -- 1 equivalent call inferred from this helper
	local entry = byPlayer[player]
	if not entry then
		return
	end

	if entry[key] then
		entry[key]:Disconnect()
		entry[key] = nil
	end

	if next(entry) == nil then
		byPlayer[player] = nil
	end
end

local function bindPlayer(player)
	if connections[player] then
		connections[player]:Disconnect()
	end

	connections[player] = player.CharacterAdded:Connect(requestRefresh)

	for k in pairs(set) do
		attachAttributeTracker(player, k)
	end
end

local function cleanupPlayer(player)
	if connections[player] then
		connections[player]:Disconnect()
		connections[player] = nil
	end

	if byPlayer[player] then
		for k, connection in pairs(byPlayer[player]) do
			connection:Disconnect()
			byPlayer[player][k] = nil
		end
		byPlayer[player] = nil
	end
end

function RaycastUtil.RegisterFriendlyResolver(id: string, fn2, priority: number?)
	assert(typeof(id) == "string" and id ~= "", "Resolver id must be a non-empty string")
	assert(typeof(fn2) == "function", "Resolver must be a function")

	sequence += 1
	valuesByKey[id] = {
		id = id,
		fn = fn2,
		priority = priority or 0,
		sequence = sequence,
	}

	rebuildFriendlyResolverOrder()
	requestRefresh() -- inferred equivalent call

	return function()
		if valuesByKey[id] then
			valuesByKey[id] = nil
			rebuildFriendlyResolverOrder()
			requestRefresh() -- inferred equivalent call
		end
	end
end

function RaycastUtil.UnregisterFriendlyResolver(key: string)
	if valuesByKey[key] then
		valuesByKey[key] = nil
		rebuildFriendlyResolverOrder()
		requestRefresh() -- inferred equivalent call
	end
end

function RaycastUtil.RegisterFriendlyAttribute(value: string)
	assert(typeof(value) == "string" and value ~= "", "Attribute name must be a non-empty string")

	if set[value] then
		return
	end

	set[value] = true

	for _, player in ipairs(Players:GetPlayers()) do
		attachAttributeTracker(player, value)
	end
	requestRefresh() -- inferred equivalent call
end

function RaycastUtil.UnregisterFriendlyAttribute(key: string)
	if not set[key] then
		return
	end

	set[key] = nil

	for _, player in ipairs(Players:GetPlayers()) do
		detachAttributeTracker(player, key) -- inferred equivalent call
	end
	requestRefresh() -- inferred equivalent call
end

function RaycastUtil.NotifyFriendlyStateChanged()
	requestRefresh() -- inferred equivalent call
end

fn = function()
	if not LocalPlayer then
		return
	end

	characters = {}
	local characters2 = {}
	for _, player in Players:GetPlayers() do
		if player ~= LocalPlayer and player.Character and playersAreFriendly(LocalPlayer, player) then -- inferred equivalent call
			table.insert(characters2, player.Character)
			table.insert(characters, player.Character)
		end
	end

	local npcRaycastCollide = workspace:FindFirstChild("NPCRaycastCollide")
	local zombies = Workspace:FindFirstChild("Zombies")
	clone = table.clone(characters2)
	if npcRaycastCollide then
		table.insert(clone, npcRaycastCollide)
	end
	if LocalPlayer.Character then
		table.insert(clone, LocalPlayer.Character)
	end
	clone3 = table.clone(clone)
	if zombies then
		table.insert(clone3, zombies)
	end
	table.insert(clone, Ignore)
	clone2 = table.clone(clone)
	if zombies then
		table.insert(clone2, zombies)
	end
	raycastParams.FilterDescendantsInstances = clone
	raycastParams2.FilterDescendantsInstances = clone2
	raycastParams3.FilterDescendantsInstances = clone3
end

local function setupPlayerBindings()
	for _, player in ipairs(Players:GetPlayers()) do
		bindPlayer(player)
	end

	Players.PlayerAdded:Connect(function(player)
		bindPlayer(player)
		requestRefresh() -- inferred equivalent call
	end)

	Players.PlayerRemoving:Connect(function(player)
		cleanupPlayer(player)
		requestRefresh() -- inferred equivalent call
	end)
end

setupPlayerBindings()
LocalPlayer.CharacterRemoving:Connect(requestRefresh)
fn()

return RaycastUtil