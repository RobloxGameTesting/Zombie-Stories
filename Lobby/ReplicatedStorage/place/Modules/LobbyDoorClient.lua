local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LobbyDoorGeometry = require(ReplicatedStorage.place.Modules:WaitForChild("LobbyDoorGeometry"))
local StreamingRebuild = require(ReplicatedStorage.place.Modules:WaitForChild("StreamingRebuild"))

local net = ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")

local function onNetEvent(p: string, callback) -- 2 equivalent calls inferred from this helper
	return net.OnClientEvent:Connect(function(p2, ...)
		if p2 == p then
			callback(...)
		end
	end)
end

local class = {}
class.__index = class

local function disconnectConnection(connection) -- 5 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function isDoorModel(model): boolean
	return model:IsA("Model") and typeof(model:GetAttribute("LobbyDoorId")) == "number"
end

local function getModelPivot(model) -- 1 equivalent call inferred from this helper
	local success, pivot = pcall(model.GetPivot, model)
	if success and typeof(pivot) == "CFrame" then
		return pivot
	end

	local primaryPart = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	return if primaryPart then primaryPart.CFrame else CFrame.new()
end

function class.new()
	local self = setmetatable({}, class)
	self.DoorsById = {}

	self.LastOpenById = {}
	self.StopMapWatch = nil
	self.WatchedMap = nil
	self.PendingStates = {}
	self.StateRetryTasks = {}
	self.SyncRetryTask = nil
	self.SyncRequestTask = nil
	self.SyncRequestAttempts = 0
	self.Initialized = false
	self.MapAddedConnection = nil
	self.StateConnection = nil
	self.SyncConnection = nil
	return self
end

function class:_clearDoorRecords(items)
	items = items or self.DoorsById
	for _, item in pairs(items) do
		for _, mover in ipairs(item.Movers) do
			if mover.TweenValue then
				mover.TweenValue:Destroy()
				mover.TweenValue = nil
			end
		end
		if item.OpenSound then
			item.OpenSound:Destroy()
			item.OpenSound = nil
		end
		if item.CloseSound then
			item.CloseSound:Destroy()
			item.CloseSound = nil
		end
	end
	table.clear(items)
end

function class:_scheduleSyncRequest()
	if self.SyncRequestTask or self.SyncRequestAttempts >= 3 then
		return
	end

	self.SyncRequestAttempts += 1
	self.SyncRequestTask = task.delay(1.05, function()
		self.SyncRequestTask = nil
		net:FireServer("LobbyDoorRequestSync")
	end)
end

function class:_buildFromMap()
	local doorsById = self.DoorsById
	local doorsByModel = {}
	local doorsById2 = {}
	local flag = false
	for _, door in pairs(doorsById) do
		doorsByModel[door.Model] = door
	end

	local map = workspace:FindFirstChild("Map")
	if not map then
		self.DoorsById = doorsById2
		self:_clearDoorRecords(doorsById)
		return false
	end

	for _, model in ipairs(map:GetDescendants()) do
		if model:IsA("Model") then
			local lobbyDoorId = model:GetAttribute("LobbyDoorId")
			if typeof(lobbyDoorId) == "number" then
				local doorRecord = LobbyDoorGeometry.buildDoorRecord(model)
				if doorRecord then
					doorRecord.DoorId = lobbyDoorId
					local door = doorsById[lobbyDoorId] or doorsByModel[doorRecord.Model]
					if not door then
						flag = true
					end
					local v = door and door.Model == doorRecord.Model and #door.Movers == #doorRecord.Movers
					if v then
						for i, mover in ipairs(doorRecord.Movers) do
							if door.Movers[i].Model ~= mover.Model then
								v = false
								break
							end
						end
					end
					if v then
						doorRecord.Open = door.Open
						for i, mover in ipairs(doorRecord.Movers) do
							local mover2 = door.Movers[i]
							mover.Closed = mover2.Closed
							mover.Open = mover2.Open
						end
						self:_snapDoor(doorRecord, doorRecord.Open)
					elseif self.LastOpenById[lobbyDoorId] then
						self:_snapDoor(doorRecord, true)
					end
					doorsById2[lobbyDoorId] = doorRecord
				end
			end
		end
	end

	self.DoorsById = doorsById2
	self:_clearDoorRecords(doorsById)
	return flag
end

function class:_ensureSound(door, open: boolean)
	local mover = door.Movers[1]
	local model = mover and mover.Model
	if not model then
		return nil
	end

	local key = open and "OpenSound" or "CloseSound"
	local entry = door[key]
	if entry and entry.Parent then
		return entry
	end

	local primaryPart = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	if not primaryPart then
		return nil
	end

	local name = open and "LobbyDoorOpenSound" or "LobbyDoorCloseSound"
	local sound
	local primaryPartSound = primaryPart:FindFirstChild(name)
	if primaryPartSound and primaryPartSound:IsA("Sound") then
		sound = primaryPartSound
	else
		sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = if open then door.OpenSoundId else door.CloseSoundId
		sound.Volume = 1
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = 8
		sound.RollOffMaxDistance = 80
		local primary = SoundService:FindFirstChild("Primary")
		if primary and primary:IsA("SoundGroup") then
			sound.SoundGroup = primary
		end
		sound.Parent = primaryPart
	end

	door[key] = sound
	return sound
end

function class:_cancelMoverTween(mover)
	if mover.TweenValue then
		mover.TweenValue:Destroy()
		mover.TweenValue = nil
	end
end

function class:_snapDoor(state, open: boolean)
	state.Open = open
	if state.DoorId then
		self.LastOpenById[state.DoorId] = open
	end
	for _, mover in ipairs(state.Movers) do
		self:_cancelMoverTween(mover)
		if mover.Model and mover.Model.Parent then
			local cframe = if open then mover.Open else mover.Closed
			pcall(function()
				mover.Model:PivotTo(cframe)
			end)
		end
	end
end

function class:_tweenDoor(door, open: boolean)
	if door.Open == open then
		return
	end
	door.Open = open
	if door.DoorId then
		self.LastOpenById[door.DoorId] = open
	end

	local sound = self:_ensureSound(door, open)
	if sound then
		sound:Play()
	end

	local tweenTime = if open then door.OpenTweenTime else door.CloseTweenTime
	for _, mover in ipairs(door.Movers) do
		if mover.Model and mover.Model.Parent then
			self:_cancelMoverTween(mover)

			local cframeValue = Instance.new("CFrameValue")
			cframeValue.Value = getModelPivot(mover.Model) -- inferred equivalent call
			mover.TweenValue = cframeValue

			local changedConnection
			changedConnection = cframeValue.Changed:Connect(function(cframe)
				if mover.Model.Parent then
					pcall(function()
						mover.Model:PivotTo(cframe)
					end)
				else
					disconnectConnection(changedConnection) -- inferred equivalent call
				end
			end)

			local value = if open then mover.Open else mover.Closed
			local tween = TweenService:Create(
				cframeValue,
				TweenInfo.new(tweenTime or door.TweenTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Value = value }
			)

			tween.Completed:Connect(function()
				disconnectConnection(changedConnection) -- inferred equivalent call
				if mover.TweenValue == cframeValue then
					mover.TweenValue = nil
				end
				cframeValue:Destroy()
			end)

			tween:Play()
		end
	end
end

function class:_applySync(p, depth: number)
	self.SyncRetryTask = nil
	local result = self:_buildFromMap()

	local open = if type(p) == "table" and type(p.open) == "table" then p.open else {}
	local flag = false
	table.clear(self.LastOpenById)
	for k in pairs(open) do
		local key = tonumber(k)
		if key and open[k] == true then
			self.LastOpenById[key] = true
		end

		if not (key and self.DoorsById[key] or workspace.StreamingEnabled) then
			flag = true
		end
	end

	for k, door in pairs(self.DoorsById) do
		self:_snapDoor(door, open[k] == true or open[tostring(k)] == true)
	end

	if not flag and not result then
		self.SyncRequestAttempts = 0
	end

	if result or flag and depth >= 3 then
		self:_scheduleSyncRequest()
	elseif flag then
		self.SyncRetryTask = task.delay(0.1, function()
			self:_applySync(p, depth + 1)
		end)
	end
end

function class:_applyPendingStates()
	for k, pendingState in pairs(self.PendingStates) do
		local door = self.DoorsById[k]
		if door then
			self.PendingStates[k] = nil
			self:_tweenDoor(door, pendingState)
		end
	end
end

function class:_retryState(id, depth: number)
	self.StateRetryTasks[id] = nil
	local result = self:_buildFromMap()
	if result then
		self:_scheduleSyncRequest()
	end
	local pendingState = self.PendingStates[id]
	local door = self.DoorsById[id]
	if door and pendingState ~= nil then
		self.PendingStates[id] = nil
		self:_tweenDoor(door, pendingState)
	elseif not door then
		if depth < 3 then
			self.StateRetryTasks[id] = task.delay(0.1, function()
				self:_retryState(id, depth + 1)
			end)
		else
			self.PendingStates[id] = nil
		end
	end
end

function class:_handleDoorState(p)
	if type(p) ~= "table" or typeof(p.id) ~= "number" or typeof(p.open) ~= "boolean" then
		return
	end

	local id = p.id
	local open = p.open
	self.LastOpenById[id] = open
	local door = self.DoorsById[id]
	if not door or not door.Model.Parent then
		if workspace.StreamingEnabled then
			return
		end
		local result = self:_buildFromMap()
		if result then
			self:_scheduleSyncRequest()
		end
		door = self.DoorsById[id]
	end

	if door then
		self.PendingStates[id] = nil
		self:_tweenDoor(door, open)
	else
		self.PendingStates[id] = open
		if not self.StateRetryTasks[id] then
			self.StateRetryTasks[id] = task.delay(0.1, function()
				self:_retryState(id, 1)
			end)
		end
	end
end

function class:_handleDoorSync(p)
	if self.SyncRetryTask then
		task.cancel(self.SyncRetryTask)
		self.SyncRetryTask = nil
	end
	if self.SyncRequestTask then
		task.cancel(self.SyncRequestTask)
		self.SyncRequestTask = nil
	end
	self:_applySync(p, 0)
end

function class:_watchMapStreaming()
	local map = workspace:FindFirstChild("Map")
	if map == self.WatchedMap then
		return
	end
	if self.StopMapWatch then
		self.StopMapWatch()
		self.StopMapWatch = nil
	end
	self.WatchedMap = map
	if not map then
		return
	end
	self.StopMapWatch = StreamingRebuild.watch(map, function()
		self:_buildFromMap()
		self:_applyPendingStates()
	end, isDoorModel)
end

function class:Init()
	if self.Initialized then
		return
	end
	self.Initialized = true

	self:_buildFromMap()
	self.StateConnection = onNetEvent("LobbyDoorState", function(p) -- inferred equivalent call
		self:_handleDoorState(p)
	end)
	self.SyncConnection = onNetEvent("LobbyDoorSync", function(p) -- inferred equivalent call
		self:_handleDoorSync(p)
	end)

	net:FireServer("LobbyDoorRequestSync")
	self:_watchMapStreaming()

	self.MapAddedConnection = workspace.ChildAdded:Connect(function(child)
		if child.Name == "Map" then
			task.defer(function()
				self:_watchMapStreaming()
				local result = self:_buildFromMap()
				self:_applyPendingStates()
				if result then
					self:_scheduleSyncRequest()
				end
			end)
		end
	end)
end

function class:Destroy()
	disconnectConnection(self.MapAddedConnection) -- inferred equivalent call
	self.MapAddedConnection = nil
	if self.StopMapWatch then
		self.StopMapWatch()
		self.StopMapWatch = nil
	end
	self.WatchedMap = nil
	table.clear(self.LastOpenById)
	disconnectConnection(self.StateConnection) -- inferred equivalent call
	self.StateConnection = nil
	disconnectConnection(self.SyncConnection) -- inferred equivalent call
	self.SyncConnection = nil

	if self.SyncRetryTask then
		task.cancel(self.SyncRetryTask)
		self.SyncRetryTask = nil
	end
	if self.SyncRequestTask then
		task.cancel(self.SyncRequestTask)
		self.SyncRequestTask = nil
	end
	for k, thread in pairs(self.StateRetryTasks) do
		task.cancel(thread)
		self.StateRetryTasks[k] = nil
	end

	self:_clearDoorRecords()
	table.clear(self.PendingStates)
	self.SyncRequestAttempts = 0
	self.Initialized = false
end

local object = class.new()

return object