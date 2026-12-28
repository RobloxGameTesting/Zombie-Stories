local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local parent = script.Parent
local LobbyUIFlags = require(parent:WaitForChild("LobbyUIFlags"))

local class = {}
class.__index = class

local function normalizeName(name): (string, number) -- 2 equivalent calls inferred from this helper
	return string.lower(name):gsub("[^%w]", "")
end

local function disconnectConnection(connection) -- 3 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function getPivot(instance)
	if instance:IsA("Model") then
		local success, pivot = pcall(instance.GetPivot, instance)
		if success and typeof(pivot) == "CFrame" then
			return pivot
		end
		if instance.PrimaryPart then
			return instance.PrimaryPart.CFrame
		end
		local basePart = instance:FindFirstChildWhichIsA("BasePart", true)
		if basePart then
			return basePart.CFrame
		end
	elseif instance:IsA("BasePart") then
		return instance.CFrame
	end
	return CFrame.new()
end

local function getRoomId(instance) -- 4 equivalent calls inferred from this helper
	local briefingRoomId = instance:GetAttribute("BriefingRoomId")
	if type(briefingRoomId) == "string" and briefingRoomId ~= "" then
		return briefingRoomId
	end

	return instance:GetFullName()
end

local function asRoomModel(model) -- 3 equivalent calls inferred from this helper
	if typeof(model) == "Instance" and model:IsA("Model") and model.Parent then
		return model
	end

	return nil
end

local function getConfiguredNormalId(tvPart, attributeName) -- 1 equivalent call inferred from this helper
	local attribute = tvPart:GetAttribute(attributeName)
	if typeof(attribute) ~= "string" then
		return nil
	end

	local success, result = pcall(function()
		return Enum.NormalId[attribute]
	end)
	if success and result then
		return result
	end

	return nil
end

local function getSurfaceFace(tvPart) -- 2 equivalent calls inferred from this helper
	local configuredNormalId = getConfiguredNormalId(tvPart, "BriefingDisplayFace") -- inferred equivalent call
	if configuredNormalId then
		return configuredNormalId
	end

	local surfaceGui = tvPart:FindFirstChildWhichIsA("SurfaceGui")
	if surfaceGui then
		return surfaceGui.Face
	end

	return Enum.NormalId.Front
end

local function getFaceSize(tvPart, surfaceFace) -- 1 equivalent call inferred from this helper
	local size = tvPart.Size
	if surfaceFace == Enum.NormalId.Left or surfaceFace == Enum.NormalId.Right then
		return size.Z, size.Y
	elseif surfaceFace == Enum.NormalId.Top or surfaceFace == Enum.NormalId.Bottom then
		return size.X, size.Z
	end
	return size.X, size.Y
end

local function getCanvasSize(tvPart, surfaceFace): Vector2
	local faceSize, v = getFaceSize(tvPart, surfaceFace) -- inferred equivalent call
	if faceSize <= 0 or v <= 0 then
		return Vector2.new(1280, 720)
	end

	local y = math.floor(1280 * (v / faceSize))
	if y <= 0 then
		y = 720
	end

	return Vector2.new(1280, y)
end

local function hideExistingSurfaceGuis(tvPart)
	local result = {}
	for _, surfaceGui in ipairs(tvPart:GetChildren()) do
		if surfaceGui:IsA("SurfaceGui") then
			table.insert(result, {
				SurfaceGui = surfaceGui,
				Enabled = surfaceGui.Enabled,
			})
			surfaceGui.Enabled = false
		end
	end
	return result
end

local function restoreHiddenSurfaceGuis(hiddenSurfaceGuis)
	for _, option in ipairs(hiddenSurfaceGuis or {}) do
		local surfaceGui = option.SurfaceGui
		if surfaceGui and surfaceGui.Parent then
			surfaceGui.Enabled = option.Enabled
		end
	end
end

function class.new()
	local self = setmetatable({}, class)

	self.Initialized = false
	self.RoomsById = {}
	self.RoomsByModel = {}
	self.Rooms = {}
	self.ActiveMounts = {}
	self.MapAddedConnection = nil
	self.MapStreamConnection = nil
	self.WatchedMap = nil
	self.PendingQueueMountGeneration = nil
	self.LastBriefingRoomId = nil
	self.LastBriefingRoomModel = nil
	self.LastQueueRoomId = nil
	self.LastQueueRoomModel = nil
	self.QueueMountGeneration = 0
	self.StoriesMountGeneration = 0

	return self
end

function class:_clearRooms()
	table.clear(self.RoomsById)
	table.clear(self.RoomsByModel)
	table.clear(self.Rooms)
end

function class:_trackRoom(room)
	if self.RoomsByModel[room.RoomModel] == nil then
		table.insert(self.Rooms, room)
	end

	self.RoomsByModel[room.RoomModel] = room
	self.RoomsById[room.Id] = room
	self.RoomsById[room.RoomModel:GetFullName()] = room
end

function class:_buildFromMap()
	self:_clearRooms()

	local map = workspace:FindFirstChild("Map")
	if not map then
		return
	end

	for _, model in ipairs(map:GetDescendants()) do
		if model:IsA("Model") and string.find(normalizeName(model.Name), "briefingroom", 1, true) then -- inferred equivalent call
			local tv = model:FindFirstChild("TV", true)
			if tv and tv:IsA("BasePart") then
				local room = {
					Id = getRoomId(model), -- inferred equivalent call
					RoomModel = model,
					TVPart = tv,
				}
				self:_trackRoom(room)
			end
		end
	end
end

function class:_trackStreamedTV(tvPart)
	local parent = tvPart.Parent
	while
		parent
		and (not parent:IsA("Model") or not string.find(normalizeName(parent.Name), "briefingroom", 1, true)) -- inferred equivalent call
	do
		parent = parent.Parent
	end
	if not parent or parent:FindFirstChild("TV", true) ~= tvPart then
		return
	end

	local room = self.RoomsByModel[parent]
	if room then
		room.TVPart = tvPart
	else
		room = {
			Id = getRoomId(parent), -- inferred equivalent call
			RoomModel = parent,
			TVPart = tvPart,
		}
		self:_trackRoom(room)
	end
	self:_reattachMounts(room)
	self:_retryPendingQueueMount(room)
end

function class:_reattachMounts(room)
	local tvPart = room.TVPart
	for _, activeMount in pairs(self.ActiveMounts) do
		local surfaceGui = activeMount.SurfaceGui
		if activeMount.RoomModel == room.RoomModel and surfaceGui and surfaceGui.Adornee ~= tvPart then
			local surfaceFace = getSurfaceFace(tvPart) -- inferred equivalent call
			surfaceGui.Adornee = tvPart
			surfaceGui.Face = surfaceFace
			surfaceGui.CanvasSize = getCanvasSize(tvPart, surfaceFace)

			for _, v in ipairs(hideExistingSurfaceGuis(tvPart)) do
				table.insert(activeMount.HiddenSurfaceGuis, v)
			end
		end
	end
end

function class:_retryPendingQueueMount(room)
	local pendingQueueMountGeneration = self.PendingQueueMountGeneration
	if pendingQueueMountGeneration == nil then
		return
	elseif pendingQueueMountGeneration ~= self.QueueMountGeneration then
		self.PendingQueueMountGeneration = nil
		return
	end

	local resolvedRoom, roomModel = self:_getResolvedRoom()
	if roomModel ~= room.RoomModel and resolvedRoom ~= room.Id then
		return
	end
	if self:MountQueueForRoom(resolvedRoom, roomModel) then
		self.PendingQueueMountGeneration = nil
		self:_rememberQueueRoom(resolvedRoom, roomModel)
	end
end

function class:_watchMapStreaming()
	local map = workspace:FindFirstChild("Map")
	if map == self.WatchedMap then
		return
	end
	disconnectConnection(self.MapStreamConnection) -- inferred equivalent call
	self.MapStreamConnection = nil
	self.WatchedMap = map
	if not map then
		return
	end
	self.MapStreamConnection = map.DescendantAdded:Connect(function(part)
		if part.Name == "TV" and part:IsA("BasePart") then
			self:_trackStreamedTV(part)
		end
	end)
end

function class:_getRoomFromModel(model)
	if not model or not model.Parent or not model:IsA("Model") then
		return nil
	end

	local room = self.RoomsByModel[model]
	if room and room.TVPart and room.TVPart.Parent then
		local roomId = getRoomId(model) -- inferred equivalent call
		if room.Id ~= roomId then
			room.Id = roomId
			self.RoomsById[roomId] = room
		end
		return room
	end

	local tv = model:FindFirstChild("TV", true)
	if not tv or not tv:IsA("BasePart") then
		return nil
	end

	local room2 = {
		Id = getRoomId(model), -- inferred equivalent call
		RoomModel = model,
		TVPart = tv,
	}
	self:_trackRoom(room2)
	return room2
end

function class:_resolveRoom(instance, instance2)
	if typeof(instance2) == "Instance" then
		local room = self:_getRoomFromModel(instance2)
		if room then
			return room
		end
	end

	if typeof(instance) == "Instance" then
		local room = self:_getRoomFromModel(instance)
		if room then
			return room
		end
	end

	return self:_getRoom(instance)
end

function class:_getRoom(key)
	if not key then
		return nil
	end

	local room = self.RoomsById[key]
	if room and room.TVPart and room.TVPart.Parent then
		return room
	end

	self:_buildFromMap()
	return self.RoomsById[key]
end

function class:_rememberBriefingRoom(lastBriefingRoomId, model)
	if type(lastBriefingRoomId) == "string" and lastBriefingRoomId ~= "" then
		self.LastBriefingRoomId = lastBriefingRoomId
	end
	local lastBriefingRoomModel = asRoomModel(model) -- inferred equivalent call
	if lastBriefingRoomModel then
		self.LastBriefingRoomModel = lastBriefingRoomModel
	end
end

function class:_rememberQueueRoom(lastQueueRoomId, model)
	if type(lastQueueRoomId) == "string" and lastQueueRoomId ~= "" then
		self.LastQueueRoomId = lastQueueRoomId
	end
	local lastQueueRoomModel = asRoomModel(model) -- inferred equivalent call
	if lastQueueRoomModel then
		self.LastQueueRoomModel = lastQueueRoomModel
	end
end

function class:_getResolvedRoom()
	return self.LastQueueRoomId or self.LastBriefingRoomId, self.LastQueueRoomModel or self.LastBriefingRoomModel
end

function class:GetBriefingRoom()
	return self.LastBriefingRoomId, self.LastBriefingRoomModel
end

function class:HasResolvedRoom(): boolean
	local resolvedRoom, v = self:_getResolvedRoom()
	return resolvedRoom ~= nil or v ~= nil
end

function class:ClearBriefingRoom(lastBriefingRoomId, model)
	local roomModel = asRoomModel(model) -- inferred equivalent call
	if lastBriefingRoomId == nil and roomModel == nil then
		self.LastBriefingRoomId = nil
		self.LastBriefingRoomModel = nil
		return
	end

	if lastBriefingRoomId and self.LastBriefingRoomId == lastBriefingRoomId then
		self.LastBriefingRoomId = nil
		self.LastBriefingRoomModel = nil
	elseif roomModel and self.LastBriefingRoomModel == roomModel then
		self.LastBriefingRoomModel = nil
	end
end

function class:_closeScreenStories()
	if not self.StoriesOnScreen then
		return
	end
	self.StoriesOnScreen = false
	require(parent:WaitForChild("BriefingStoriesController")).Close()

	if LobbyUIFlags.Queue then
		require(parent:WaitForChild("QueueController")).ClearPreview()
	end
end

function class:MountQueuePreview()
	if not LobbyUIFlags.Queue then
		return false
	end
	for _, activeMount in pairs(self.ActiveMounts) do
		if activeMount.IsFusionQueue then
			return true
		end
	end

	local resolvedRoom, v = self:_getResolvedRoom()
	if not resolvedRoom and not v then
		return false
	end

	local storiesOnScreen = self.StoriesOnScreen
	self.StoriesOnScreen = false
	local result = self:MountQueueForRoom(resolvedRoom, v)
	self.StoriesOnScreen = storiesOnScreen
	return result
end

function class:CancelStoriesMount()
	self.StoriesMountGeneration += 1
	self:_closeScreenStories()
end

function class:CancelQueueMount()
	self.QueueMountGeneration += 1
end

function class:UnmountResolvedRoom()
	self:UnmountForRoom(self.LastQueueRoomId or self.LastBriefingRoomId)
	self:UnmountForRoom(self.LastQueueRoomModel or self.LastBriefingRoomModel)
end

function class:ResetResolvedRoomState()
	self:CancelQueueMount()
	self:CancelStoriesMount()
	self.LastQueueRoomId = nil
	self.LastQueueRoomModel = nil
	self.LastBriefingRoomId = nil
	self.LastBriefingRoomModel = nil
end

function class:_createSurfaceGui(room, name)
	local tvPart = room.TVPart
	local surfaceFace = getSurfaceFace(tvPart) -- inferred equivalent call
	local result = hideExistingSurfaceGuis(tvPart)

	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = name
	surfaceGui.Adornee = tvPart
	surfaceGui.Face = surfaceFace
	surfaceGui.LightInfluence = 0

	surfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud

	surfaceGui.PixelsPerStud = 100
	surfaceGui.CanvasSize = getCanvasSize(tvPart, surfaceFace)
	surfaceGui.AlwaysOnTop = false
	pcall(function()
		surfaceGui.ResetOnSpawn = false
	end)
	surfaceGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

	return surfaceGui, result
end

function class:_mountFusionForRoom(value, instance, name, kind: string, QueueController): boolean
	local room = self:_resolveRoom(value, instance)
	if not room then
		warn("[BriefingRoomTVClient] Unable to resolve briefing room TV for room:", value, instance)
		return false
	end

	local instance2 = type(value) == "string" and value ~= "" and value or room.Id

	self:UnmountForRoom(instance2)
	local keys = {}
	for key, activeMount in pairs(self.ActiveMounts) do
		if kind == "Queue" and activeMount.IsFusionQueue or kind == "Stories" and activeMount.IsFusionStories then
			table.insert(keys, key)
		end
	end
	for _, key in ipairs(keys) do
		self:UnmountForRoom(key)
	end

	local surfaceGui, hiddenSurfaceGuis = self:_createSurfaceGui(room, name)
	local activeMount = {
		SurfaceGui = surfaceGui,
		HiddenSurfaceGuis = hiddenSurfaceGuis,
		RoomModel = room.RoomModel,
		IsFusionQueue = kind == "Queue",
		IsFusionStories = kind == "Stories",
	}

	if not QueueController.MountToSurface(surfaceGui) then
		surfaceGui:Destroy()
		restoreHiddenSurfaceGuis(hiddenSurfaceGuis)
		return false
	end

	self.ActiveMounts[instance2] = activeMount
	return true
end

function class:MountStoriesForRoom(_, _): boolean
	if not LobbyUIFlags.HostJoin then
		return false
	end

	local BriefingStoriesController = require(parent:WaitForChild("BriefingStoriesController"))
	BriefingStoriesController.Init()
	if not BriefingStoriesController.MountToScreen() then
		return false
	end

	BriefingStoriesController.Open(self.StoriesInitialSelection)
	self.StoriesInitialSelection = nil
	self.StoriesOnScreen = true

	if self:MountQueuePreview() then
		require(parent:WaitForChild("QueueController")).SetPreview(nil)
	end
	return true
end

function class:MountStoriesForModel(p, p2)
	return self:MountStoriesForRoom(p2, p)
end

function class:SetStoriesInitialSelection(storiesInitialSelection)
	self.StoriesInitialSelection = storiesInitialSelection
end

function class:ConfigureStories(callbacks)
	local BriefingStoriesController = require(parent:WaitForChild("BriefingStoriesController"))
	BriefingStoriesController.SetCallbacks(callbacks)
end

function class:MountStoriesForResolvedRoom(lastBriefingRoomId, model, flag): boolean
	if not flag then
		return false
	end

	self:_rememberBriefingRoom(lastBriefingRoomId, model)
	self:CancelStoriesMount()
	local storiesMountGeneration = self.StoriesMountGeneration

	local function tryMount(): boolean -- 3 equivalent calls inferred from this helper
		if storiesMountGeneration ~= self.StoriesMountGeneration then
			return true
		end

		local resolvedRoom, v = self:_getResolvedRoom()
		if not resolvedRoom and not v then
			return false
		end

		return self:MountStoriesForRoom(resolvedRoom, v) == true
	end

	if tryMount() then -- inferred equivalent call
		return true
	end

	task.defer(function()
		if tryMount() then -- inferred equivalent call
			return
		end

		for _ = 1, 5 do
			task.wait(0.1)
			if tryMount() then -- inferred equivalent call
				return
			end
		end

		warn("[MenuScript] Unable to resolve assigned briefing room TV for stories UI")
	end)

	return false
end

function class:MountQueueForRoom(value, instance)
	if not LobbyUIFlags.Queue then
		return false
	end

	local QueueController = require(parent:WaitForChild("QueueController"))
	QueueController.Init()
	return self:_mountFusionForRoom(value, instance, "BriefingRoomQueueSurfaceGui", "Queue", QueueController)
end

function class:MountQueueForModel(p, value)
	return self:MountQueueForRoom(value, p)
end

function class:MountQueueForResolvedRoom(lastQueueRoomId, model, flag): boolean
	self:CancelStoriesMount()
	if not flag then
		return false
	end

	self:_rememberQueueRoom(lastQueueRoomId, model)
	self:CancelQueueMount()
	local queueMountGeneration = self.QueueMountGeneration

	local function tryMount(): boolean -- 3 equivalent calls inferred from this helper
		if queueMountGeneration ~= self.QueueMountGeneration then
			return true
		end

		local resolvedRoom, model = self:_getResolvedRoom()
		if not resolvedRoom and not model then
			return false
		end

		if not self:MountQueueForRoom(resolvedRoom, model) then
			return false
		end

		self:_rememberQueueRoom(resolvedRoom, model)
		return true
	end

	if tryMount() then -- inferred equivalent call
		return true
	end

	task.defer(function()
		if tryMount() then -- inferred equivalent call
			return
		end

		for _ = 1, 5 do
			task.wait(0.1)
			if tryMount() then -- inferred equivalent call
				return
			end
		end

		if workspace.StreamingEnabled then
			self.PendingQueueMountGeneration = queueMountGeneration
		else
			warn("[MenuScript] Unable to resolve assigned briefing room TV for queue UI")
		end
	end)

	return false
end

function class:MountQueueReadoutForRoom(value, p)
	return self:MountQueueForRoom(value, p)
end

function class:UnmountForRoom(instance)
	self:_closeScreenStories()
	if not instance then
		return
	end

	local key = instance
	if typeof(instance) == "Instance" then
		local room = self:_getRoomFromModel(instance)
		key = room and room.Id or nil
	end
	if not key then
		return
	end

	local activeMount = self.ActiveMounts[key]
	if not activeMount and typeof(instance) == "Instance" then
		for k, activeMount2 in pairs(self.ActiveMounts) do
			if activeMount2.RoomModel == instance then
				key = k
				activeMount = activeMount2
				break
			end
		end
	end
	if not activeMount then
		return
	end

	self.ActiveMounts[key] = nil

	if activeMount.IsFusionQueue then
		local QueueController = require(parent:WaitForChild("QueueController"))
		QueueController.Detach()
	elseif activeMount.IsFusionStories then
		local BriefingStoriesController = require(parent:WaitForChild("BriefingStoriesController"))
		BriefingStoriesController.Close()
		BriefingStoriesController.Detach()
	end

	if activeMount.SurfaceGui then
		activeMount.SurfaceGui:Destroy()
	end

	restoreHiddenSurfaceGuis(activeMount.HiddenSurfaceGuis)
end

function class:ResolveRoomIdByProximity(value: number?)
	value = value or 50

	local character = LocalPlayer.Character
	if not character then
		return nil
	end

	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart or not humanoidRootPart:IsA("BasePart") then
		return nil
	end

	if #self.Rooms == 0 then
		self:_buildFromMap()
	end

	local id
	local maxDistance = value
	for _, room in ipairs(self.Rooms) do
		if room.TVPart and room.TVPart.Parent then
			local distance = (room.TVPart.Position - humanoidRootPart.Position).Magnitude
			if distance <= maxDistance then
				maxDistance = distance
				id = room.Id
			end
		elseif room.RoomModel and room.RoomModel.Parent then
			local distance = (getPivot(room.RoomModel).Position - humanoidRootPart.Position).Magnitude
			if distance <= maxDistance then
				maxDistance = distance
				id = room.Id
			end
		end
	end

	return id
end

function class:Init()
	if self.Initialized then
		return
	end
	self.Initialized = true

	self:_buildFromMap()
	self:_watchMapStreaming()

	self.MapAddedConnection = workspace.ChildAdded:Connect(function(child)
		if child.Name == "Map" then
			task.defer(function()
				self:_buildFromMap()
				self:_watchMapStreaming()
			end)
		end
	end)
end

function class:Destroy()
	local keys = {}
	for key in pairs(self.ActiveMounts) do
		table.insert(keys, key)
	end

	for _, key in ipairs(keys) do
		self:UnmountForRoom(key)
	end

	disconnectConnection(self.MapAddedConnection) -- inferred equivalent call
	self.MapAddedConnection = nil
	disconnectConnection(self.MapStreamConnection) -- inferred equivalent call
	self.MapStreamConnection = nil
	self.WatchedMap = nil
	self.PendingQueueMountGeneration = nil

	self:_clearRooms()
	self.Initialized = false
end

local object = class.new()

return object