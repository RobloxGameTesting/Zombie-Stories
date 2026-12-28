local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local common = game.ReplicatedStorage.common
local LocalPlayer = game.Players.LocalPlayer
local redEvents = game.ReplicatedStorage.common.RedEvents

local Pathfinder = require("@self/Pathfinder")
local Signal = require(common.Signal)
local Objectives

local isServer = game:GetService("RunService"):IsServer()
local ReplicateObjective = require(redEvents.General.ReplicateObjective)
local instances = {}

local agentParameters = {
	AgentRadius = 2,
	AgentHeight = 5,
	AgentCanJump = true,
	WaypointSpacing = math.huge,
}

local set = {
	ShowInList = true,
	ShowAnnouncements = true,
	AnnouncementGroup = true,
	Type = true,
	Text = true,
	IsPrimary = true,
	MarkerMap = true,
	MarkerPositions = true,
	MarkerParts = true,
	Location = true,
	UsePathfinding = true,
	CompletionProgress = true,
	Progress = true,
	ProgressTotal = true,
	TargetPlayers = true,
	ImageID = true,
	AccentColor = true,
	ProgressFormat = true,
	NewSoundId = true,
	CompleteSoundId = true,
}

if not isServer then
	local hudController = game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.HUDController
	Objectives = require(hudController.HUDElements.Objectives)
end

local Objective = {}
Objective.__index = Objective

Objective.Completed = Signal.new()

function Objective:__index(key)
	local result = rawget(self, key)
	if set[key] then
		return rawget(self, "Properties")[key]
	elseif result ~= nil then
		return result
	end
	return Objective[key]
end

function Objective:__newindex(key, value)
	if set[key] then
		self:_SetProperty(key, value)
	else
		rawset(self, key, value)
	end
end

function Objective.new(propertyTable, identifier: string?)
	local isLocal = not isServer and identifier == nil
	identifier = identifier or HttpService:GenerateGUID(false)

	assert(propertyTable ~= nil, "Must pass a property table")
	assert(propertyTable.Type ~= nil, "Must pass a Type in the propertyTable")
	assert(propertyTable.Text ~= nil, "Must pass text in the propertyTable")

	propertyTable.MarkerParts = formatMarkerParts(propertyTable.MarkerParts, identifier, isLocal)

	local state = {
		ShowInList = propertyTable.ShowInList ~= false,
		ShowAnnouncements = propertyTable.ShowAnnouncements ~= false,
		AnnouncementGroup = propertyTable.AnnouncementGroup,
		Type = propertyTable.Type,
		Text = propertyTable.Text,
		IsPrimary = propertyTable.IsPrimary,
		MarkerMap = propertyTable.MarkerMap,
		MarkerPositions = propertyTable.MarkerPositions,
		MarkerParts = propertyTable.MarkerParts,
		Location = propertyTable.Location,
		UsePathfinding = propertyTable.UsePathfinding,
		Progress = propertyTable.Progress,
		CompletionProgress = propertyTable.CompletionProgress,
		ProgressTotal = propertyTable.ProgressTotal or 1,
		ImageID = propertyTable.ImageID,
		AccentColor = propertyTable.AccentColor,
		ProgressFormat = propertyTable.ProgressFormat,
		NewSoundId = propertyTable.NewSoundId,
		CompleteSoundId = propertyTable.CompleteSoundId,
	}

	if
		not propertyTable.ProgressTotal
		and (state.Type == "kill" or state.Type == "collect" or state.Type == "find" or state.Type == "interact")
		and not state.ProgressFormat
	then
		state.ProgressFormat = ""
	end

	if state.MarkerPositions then
		local flag = true
		if typeof(state.MarkerPositions) == "table" then
			if next(state.MarkerPositions) ~= nil and typeof(state.MarkerPositions[1]) ~= "Vector3" then
				flag = false
			end
		elseif typeof(state.MarkerPositions) ~= "Vector3" then
			flag = false
		end
		if not flag then
			error("MarkerPositions must be of type Vector3 or array of Vector3")
		end
	elseif not isServer and state.MarkerParts and not isLocal then
		assert(state.MarkerParts.Count ~= nil, "MarkerParts table needs a count")
		state.MarkerParts.Parts = getUnreplicatedParts(identifier, state.MarkerParts.Count)
	end

	if
		state.Type == "kill"
		or state.Type == "find"
		or state.Type == "collect"
		or state.Type == "interact"
		or state.Type == "money"
	then
		if not state.Progress then
			state.Progress = 0
		end
	elseif propertyTable.Type ~= "move" then
		error("Type must be either kill, find, collect, interact, or move")
	end

	if isServer then
		local self = {
			_Identifier = identifier,
			_ServerProperties = {},
			Properties = state,
			_Destroyed = false,
		}

		instances[self._Identifier] = self

		local v = {
			Type = "Add",
			PropertyTable = state,
			Identifier = identifier,
		}

		local targetPlayers = propertyTable.TargetPlayers

		if targetPlayers then
			ReplicateObjective:FireClients(targetPlayers, v)
		else
			ReplicateObjective:FireAllClients(v)
		end

		if targetPlayers then
			self._ServerProperties.TargetPlayers = targetPlayers
		end

		if Objective.CombatObserver and state.Type == "kill" and state.IsPrimary ~= false and not targetPlayers then
			Objective.CombatObserver.begin(self)
		end
		return setmetatable(self, Objective)
	end
	local self = {
		_Identifier = identifier,
		Properties = state,
		_IsLocal = isLocal,
		_Destroyed = false,
	}

	setmetatable(self, Objective)

	instances[self._Identifier] = self

	state.ObjectiveType = state.Type

	if state.ShowInList then
		Objectives:AddObjective(state, identifier)
	end

	if state.Location and state.UsePathfinding and not state.MarkerMap then
		self:_RunServicePathfinding()
	elseif state.Location and not state.MarkerMap then
		self._LocationMarker = self:AddMarker(state.Location)
	elseif state.MarkerMap then
		self:_UpdateMarkerMap()
	else
		if state.MarkerParts then
			self:AddMarkers(state.MarkerParts.Parts)
		end

		if state.MarkerPositions then
			self:AddMarkers(state.MarkerPositions)
		end
	end

	if state.Type == "move" then
		self:_RunMoveProgressUpdates()
	end

	return self
end

function Objective:AddMarker(value)
	local marker = Objectives:AddMarker(
		self.Properties,
		value,
		nil,
		self._Identifier
	)
	if typeof(value) == "Vector3" then
		if not self._MarkerPositionIdentifiers then
			self._MarkerPositionIdentifiers = {}
		end
		table.insert(self._MarkerPositionIdentifiers, marker)
	elseif typeof(value) == "Instance" then
		if not self._MarkerPartIdentifiers then
			self._MarkerPartIdentifiers = {}
		end
		table.insert(self._MarkerPartIdentifiers, marker)
	end
	return marker
end

function Objective:AddMarkers(value)
	if typeof(value) == "table" and next(value) == nil then
		return
	end
	local flag = true

	if typeof(value) == "Vector3" then
		self:AddMarker(value)
	elseif typeof(value) == "table" and value[1] then
		if typeof(value[1]) == "Vector3" then
			for _, value2 in value do
				self:AddMarker(value2)
			end
		elseif typeof(value[1]) == "Instance" then
			for _, value2 in value do
				self:AddMarker(value2)
			end
		else
			flag = false
		end
	else
		flag = false
	end
	if not flag then
		error("Markers must be of type Vector3, {Vector3}, or {BasePart}")
	end
end

function Objective:AppendPlayer(player)
	local targetPlayers = {}
	local targetPlayers2 = self._ServerProperties.TargetPlayers
	if targetPlayers2 then
		for _, targetPlayer in targetPlayers2.value do
			table.insert(targetPlayers, targetPlayer)
		end
		if not table.find(targetPlayers2.value, player) then
			table.insert(targetPlayers, player)
		end
	else
		table.insert(targetPlayers, player)
	end
	self.TargetPlayers = targetPlayers
end

function Objective:Destroy(wasCompleted: boolean?)
	if isServer and Objective.CombatObserver then
		if wasCompleted then
			Objective.CombatObserver.finish(self)
		else
			Objective.CombatObserver.cancel(self)
		end
	end
	if wasCompleted then
		Objective.Completed:Fire(self)
	end
	if isServer then
		local v = {
			Type = "Destroy",
			Identifier = self._Identifier,
			WasCompleted = wasCompleted or false,
		}
		if self._ServerProperties.TargetPlayers then
			ReplicateObjective:FireClients(self._ServerProperties.TargetPlayers, v)
		else
			ReplicateObjective:FireAllClients(v)
		end

		instances[self._Identifier] = nil
	elseif not self._Destroyed then
		Objectives:RemoveObjective(self._Identifier, wasCompleted)

		self:_IterateMarkers(function(p)
			Objectives:RemoveMarker(p)
		end)

		self:_StopMarkerPathfinding()

		self:_StopMoveProgressUpdates()
		self._Destroyed = true
		instances[self._Identifier] = nil
	end
end

function Objective:Remove()
	self:Destroy()
end

function Objective:Complete()
	self:Destroy(true)
end

function Objective:_UpdateMarkerMap()
	self:_IterateMarkers(function(p)
		Objectives:RemoveMarker(p)
	end)
	self._MarkerPositionIdentifiers = {}
	self._MarkerPartIdentifiers = {}
	self._LocationMarker = nil

	if self.Properties.MarkerMap then
		self:_RunMarkerPathfinding()
	else
		self:_StopMarkerPathfinding()
		if self.Properties.Location and not self.Properties.UsePathfinding then
			self._LocationMarker = self:AddMarker(self.Properties.Location)
		end
	end
end

function Objective:_RunMarkerPathfinding()
	assert(self.Properties.MarkerMap, "This objective has node map for markers")

	local now = tick()
	self._PathfindingCode = now
	task.defer(function()
		local localPlayer = game.Players.LocalPlayer
		local v
		local markerMap = self.Properties.MarkerMap
		local path, v2, i, position, lastCharacter, lastPosition, lastValue
		local duration = 0.2

		while task.wait(duration) and now == self._PathfindingCode do
			local character = localPlayer.Character
			local humanoidRootPartPosition
			if character then
				local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
				if humanoidRootPart then
					humanoidRootPartPosition = humanoidRootPart.Position
				end
			end

			local location = self.Properties.Location
			local v3
			if location then
				if typeof(location) == "Vector3" then
					v3 = location
				elseif typeof(location) == "Instance" and location:IsA("BasePart") then
					v3 = location.Position
				end
			end

			if markerMap:GetAttribute("NodeVerticalWeight") ~= nil then
				local value
				duration = 0.2
				if humanoidRootPartPosition and v3 and Pathfinder:Init(markerMap) then
					local nearestNode = Pathfinder:FindNearestNode(v3)
					local v4 = lastPosition and (humanoidRootPartPosition - lastPosition).Magnitude > 24
					local v5 = path and not path[i] and (humanoidRootPartPosition - v3).Magnitude > 18
					if path and path[i] then
						local v6 = path[i - 1] or path[1]
						local entry = path[i]
						local vector = entry - v6
						local alpha
						if vector.Magnitude > 0 then
							alpha = math.clamp((humanoidRootPartPosition - v6):Dot(vector) / vector:Dot(vector), 0, 1)
						else
							alpha = 0
						end

						v5 = (humanoidRootPartPosition - v6:Lerp(entry, alpha)).Magnitude > 18
					end

					if nearestNode.Position ~= position or character ~= lastCharacter or v4 or v5 or not path then
						path, v2 = Pathfinder:FindPath(humanoidRootPartPosition, v3, nil, nearestNode)
						i = 1
						position = nearestNode.Position
						lastCharacter = character
					end
					while v2[i] and Pathfinder:ReachedNode(humanoidRootPartPosition, v2[i]) do
						i += 1
					end
					if v2[i] and v2[i].ReachRadius then
						duration = 0.05
					end
					value = path[i] or v3
				else
					path = nil
				end
				lastPosition = humanoidRootPartPosition
				if value ~= lastValue then
					self:_IterateMarkers(function(p)
						Objectives:RemoveMarker(p)
					end)
					self._MarkerPositionIdentifiers = {}
					if value then
						self:AddMarker(value)
					end
					lastValue = value
				end
			else
				self:_IterateMarkers(function(p)
					Objectives:RemoveMarker(p)
				end)

				if humanoidRootPartPosition and v3 and Pathfinder:Init(markerMap) then
					local path2 = Pathfinder:FindPath(humanoidRootPartPosition, v3) or {}

					if #path2 >= 1 then
						if (humanoidRootPartPosition - path2[1]).Magnitude < 10 then
							v = table.remove(path2, 1)
						elseif v == path2[1] then
							table.remove(path2, 1)
						end
					end

					if #path2 == 0 then
						self:AddMarker(self.Properties.Location)
					else
						self:AddMarker(path2[1])
					end
				end
			end
		end
	end)
end

function Objective:_StopMarkerPathfinding()
	self._PathfindingCode = nil
end

function Objective:_RunServicePathfinding()
	local now = tick()
	self._PathfindingCode = now
	task.defer(function()
		local localPlayer = game.Players.LocalPlayer
		local path = PathfindingService:CreatePath(agentParameters)
		local waypoints = {}
		local i = 1
		local lastTime = 0
		local foundValue

		while task.wait(0.2) and now == self._PathfindingCode do
			local character = localPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
			local position = humanoidRootPart and humanoidRootPart.Position

			local location = self.Properties.Location
			local v
			if typeof(location) == "Vector3" then
				v = location
			elseif typeof(location) == "Instance" and location:IsA("BasePart") then
				v = location.Position
			end
			if not position or not v then
				continue
			end

			if os.clock() - lastTime >= 1 then
				lastTime = os.clock()
				local success = pcall(path.ComputeAsync, path, position, v)
				if now ~= self._PathfindingCode then
					break
				end
				if success and path.Status == Enum.PathStatus.Success then
					waypoints = path:GetWaypoints()
					i = 2
				else
					waypoints = {}
				end
			end

			while waypoints[i] and (waypoints[i].Position - position).Magnitude < 8 do
				i += 1
			end
			local value = if waypoints[i] then waypoints[i].Position else v

			if not foundValue or (foundValue - value).Magnitude > 1 then
				self:_IterateMarkers(function(p)
					Objectives:RemoveMarker(p)
				end)
				self._MarkerPositionIdentifiers = {}
				self:AddMarker(value)
				foundValue = value
			end
		end
	end)
end

function Objective:_RunMoveProgressUpdates()
	self._IsMoveProgressRunning = true
	task.defer(function()
		local localPlayer = game.Players.LocalPlayer
		while task.wait(0.2) and self._IsMoveProgressRunning do
			local character = localPlayer.Character
			local position
			if character then
				local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
				if humanoidRootPart then
					position = humanoidRootPart.Position
				end
			end

			local location = self.Properties.Location
			local v
			if location then
				if typeof(location) == "Vector3" then
					v = location
				elseif typeof(location) == "Instance" and location:IsA("BasePart") then
					v = location.Position
				end
			end

			if position and v then
				Objectives:UpdateProgress(self._Identifier, math.floor((position - v).Magnitude * 0.28))
			end
		end
	end)
end

function Objective:_StopMoveProgressUpdates()
	self._IsMoveProgressRunning = nil
end

function Objective:_SetProperty(key: string, targetPlayers)
	if set[key] then
		local property = self.Properties[key]
		if key ~= "TargetPlayers" then
			self.Properties[key] = targetPlayers
		end

		if isServer then
			if key == "MarkerParts" then
				targetPlayers = formatMarkerParts(targetPlayers, self._Identifier)
			end

			if key == "TargetPlayers" then
				local targetPlayers2
				local targetPlayers3 = self._ServerProperties.TargetPlayers

				if targetPlayers3 then
					for _, targetPlayer in targetPlayers do
						if not table.find(targetPlayers3.value, targetPlayer) then
							if not targetPlayers2 then
								targetPlayers2 = {}
							end
							table.insert(targetPlayers2, targetPlayer)
						end
					end

					for _, player in targetPlayers3.value do
						if not table.find(targetPlayers, player) then
							ReplicateObjective:FireClient(player, {
								Type = "Destroy",
								Identifier = self._Identifier,
								WasCompleted = false,
							})
						end
					end
				end

				self._ServerProperties.TargetPlayers = targetPlayers

				if targetPlayers2 then
					local v = {
						Type = "Add",
						PropertyTable = self.Properties,
						Identifier = self._Identifier,
					}

					ReplicateObjective:FireClients(targetPlayers2, v)
				end

				return
			end

			local v = {
				Type = "PropertyChanged",
				Identifier = self._Identifier,
				Index = key,
				Value = targetPlayers,
			}
			if self._ServerProperties.TargetPlayers then
				ReplicateObjective:FireClients(self._ServerProperties.TargetPlayers, v)
			else
				ReplicateObjective:FireAllClients(v)
			end
		elseif key == "Text" then
			Objectives:SetObjectiveText(self._Identifier, targetPlayers)
			self:_IterateMarkers(function(p)
				Objectives:SetMarkerText(p, targetPlayers)
			end)
		elseif key == "MarkerPositions" and not self.MarkerMap then
			if self._MarkerPositionIdentifiers then
				for _, markerPositionIdentifier in self._MarkerPositionIdentifiers do
					Objectives:RemoveMarker(markerPositionIdentifier)
				end
			end

			self:AddMarkers(targetPlayers)
		elseif key == "MarkerParts" and not self.MarkerMap then
			targetPlayers = formatMarkerParts(targetPlayers, self._Identifier, self._IsLocal)
			self.Properties[key] = targetPlayers

			if not self._IsLocal then
				targetPlayers.Parts = getUnreplicatedParts(self._Identifier, targetPlayers.Count)
			end

			if self._MarkerPartIdentifiers then
				for _, markerPartIdentifier in self._MarkerPartIdentifiers do
					Objectives:RemoveMarker(markerPartIdentifier)
				end
			end
			self._MarkerPartIdentifiers = {}

			self:AddMarkers(targetPlayers.Parts)
		elseif key == "Progress" then
			Objectives:UpdateProgress(self._Identifier, targetPlayers)
		elseif key == "ProgressTotal" then
			Objectives:UpdateProgress(self._Identifier, nil, targetPlayers)
		elseif key == "ProgressFormat" then
			Objectives:UpdateProgress(self._Identifier)
		elseif key == "IsPrimary" then
			Objectives:SetIsPrimary(self._Identifier, targetPlayers)
		elseif key == "MarkerMap" then
			self:_UpdateMarkerMap()
		elseif key == "Location" and not self.Properties.MarkerMap and not self.Properties.UsePathfinding then
			if self._LocationMarker then
				Objectives:RemoveMarker(self._LocationMarker)
				local identifiers
				if typeof(property) == "Vector3" then
					identifiers = self._MarkerPositionIdentifiers
				else
					identifiers = self._MarkerPartIdentifiers
				end
				local index = identifiers and table.find(identifiers, self._LocationMarker)
				if index then
					table.remove(identifiers, index)
				end
			end
			self._LocationMarker = if targetPlayers then self:AddMarker(targetPlayers) else nil
		end
	end
end

function Objective:_IterateMarkers(callback)
	if self._MarkerPositionIdentifiers then
		for _, markerPositionIdentifier in self._MarkerPositionIdentifiers do
			callback(markerPositionIdentifier)
		end
	end
	if self._MarkerPartIdentifiers then
		for _, markerPartIdentifier in self._MarkerPartIdentifiers do
			callback(markerPartIdentifier)
		end
	end
end

function getUnreplicatedPart(tag: string)
	local unreplicatedPart = CollectionService:GetTagged(tag)[1]
	while unreplicatedPart == nil do
		unreplicatedPart = CollectionService:GetInstanceAddedSignal(tag):Wait()
	end
	return unreplicatedPart
end

function getUnreplicatedParts(tag: string, count: number)
	local instances
	repeat
		instances = CollectionService:GetTagged(tag)
		if count > #instances then
			CollectionService:GetInstanceAddedSignal(tag):Wait()
		end
	until count <= #instances
	return instances
end

function formatMarkerParts(parts, tag, flag)
	if parts then
		if typeof(parts) == "table" and not parts.Parts then
			assert(
				#parts == 0 or typeof(parts[1]) == "Instance" and parts[1]:IsA("BasePart"),
				"MarkerParts table must be an array of BaseParts"
			)

			parts = {
				Parts = parts,
				Count = #parts,
			}
		elseif typeof(parts) == "Instance" and parts:IsA("BasePart") then
			parts = {
				Parts = { parts },
				Count = 1,
			}
		elseif not parts.Parts then
			error("MarkerParts must be {BasePart} or BasePart")
		end

		if flag then
			return parts
		end

		if typeof(parts) == "Instance" then
			CollectionService:AddTag(parts, tag)
		elseif typeof(parts) == "table" then
			for _, instance in parts.Parts do
				CollectionService:AddTag(instance, tag)
			end
		end

		return parts
	end
	return nil
end

if isServer then
	ReplicateObjective:SetServerListener(function(player, _)
		for identifier, instance in instances do
			if
				instance._ServerProperties.TargetPlayers
				and not table.find(instance._ServerProperties.TargetPlayers, player)
			then
				continue
			end

			local v = {
				Type = "Add",
				PropertyTable = instance.Properties,
				Identifier = identifier,
			}
			ReplicateObjective:FireClient(player, v)
		end
	end)
else
	ReplicateObjective:SetClientListener(function(data)
		if data.Type == "Add" then
			local instance = instances[data.Identifier]
			if instance then
				instance:Destroy()
			end
			Objective.new(data.PropertyTable, data.Identifier)
		elseif data.Type == "Destroy" then
			local instance = instances[data.Identifier]
			if instance then
				instance:Destroy(data.WasCompleted)
			end
		elseif data.Type == "PropertyChanged" then
			local instance = instances[data.Identifier]
			if instance then
				instance:_SetProperty(data.Index, data.Value)
			end
		end
	end)

	ReplicateObjective:FireServer()
end

return Objective