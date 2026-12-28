local isServer = game:GetService("RunService"):IsServer()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local aiClasses = game.ReplicatedStorage.common:WaitForChild("NPCs_Shared"):WaitForChild("AIClasses")
local common = game.ReplicatedStorage.common
local redEvents = game.ReplicatedStorage.common.RedEvents

local aiClassesByChildName = {}
local function findClientClass(childName: string)
	if aiClassesByChildName[childName] then return aiClassesByChildName[childName] end

	local aiClass = aiClasses:FindFirstChild(childName)
	if not aiClass then
		for _, childName2 in { "place", "arc", "chapter" } do
			local child = ReplicatedStorage:FindFirstChild(childName2)
			if not child then
				continue
			end
			local npcs_Shared = child:FindFirstChild("NPCs_Shared")
			if not npcs_Shared then
				continue
			end
			local npcsSharedAiClasses = npcs_Shared:FindFirstChild("AIClasses")
			if npcsSharedAiClasses then
				aiClass = npcsSharedAiClasses:FindFirstChild(childName)
				if aiClass then
					break
				end
			end
		end
	end

	if aiClass then aiClassesByChildName[childName] = aiClass end
	return aiClass
end

local NPCRegistry = require(common.NPCRegistry)
local CompatibilityPatcher = require("@self/CompatibilityPatcher")

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local CreateMirrorClassEvent = require(redEvents.NPC.CreateMirrorClassEvent)
local RequestExistingNPCs = require(redEvents.NPC.RequestExistingNPCs)
local NPCReflectionEvent = require(redEvents.NPC.NPCReflectionEvent)
local states = {}
local states2 = {}
local dict = {}
local byUid = {}
local uidSet = {}
local byUid2 = {}
local statesByUid = {}

local ClassMirror = {}

if not isServer then
	local flag = false
	local currentDt = 0

	game:GetService("RunService").Heartbeat:Connect(function(dt: number)
		debug.profilebegin("Client NPC")

		local npcRotation = GameState.LocalState.NPCRotation

		local allNPCs = NPCRegistry:GetAllNPCs()
		flag = not flag

		local hrps = {}
		local list = {}
		for _, allNPC in allNPCs do
			if allNPC.MoveTo and not allNPC.Ragdolling then
				local rotation
				if allNPC.AlignDirection then
					rotation = allNPC.AlignDirection.Rotation
				elseif allNPC.RotateTowards then
					local vector3 = Vector3.new(
						allNPC.RotateTowards.Position.X,
						allNPC.HRP.Position.Y,
						allNPC.RotateTowards.Position.Z
					)
					local cframe = CFrame.new(allNPC.HRP.Position, vector3)
					rotation = cframe - cframe.Position
				end

				if rotation then
					if allNPC.Rotation then
						allNPC.Rotation = allNPC.Rotation:Lerp(rotation, dt * 5)
					else
						allNPC.Rotation = rotation
					end
				end

				table.insert(hrps, allNPC.HRP)

				local alpha = math.clamp(dt * (allNPC.WalkSpeed / 2), 0, 1)
				local product = CFrame.new(allNPC.MoveTo) * npcRotation * (allNPC.Rotation or CFrame.new())
				if allNPC.GetRenderPosition then
					local renderPosition = allNPC:GetRenderPosition() or allNPC.MoveTo
					local renderRotation = (allNPC.RenderRotation or allNPC.HRP.CFrame.Rotation):Lerp(
						product.Rotation,
						alpha
					)
					local cframe = CFrame.new(renderPosition) * renderRotation
					if allNPC.GetRenderCFrame then
						allNPC.RenderRotation = renderRotation
						cframe = allNPC:GetRenderCFrame(cframe, dt)
					end
					table.insert(list, cframe)
				else
					table.insert(list, allNPC.HRP.CFrame:Lerp(product, alpha))
				end
			end
		end

		if #hrps > 0 then
			workspace:BulkMoveTo(hrps, list, Enum.BulkMoveMode.FireCFrameChanged)
		end

		local sum = dt + currentDt
		for _, allNPC in allNPCs do
			if not allNPC.FastThink then
				continue
			end
			allNPC:FastThink(dt)

			local v = flag and allNPC.UID % 2 == 1 or not flag and allNPC.UID % 2 == 0
			if v then
				allNPC:ClientThink(sum)
			end
		end

		currentDt = dt

		debug.profileend()
	end)
end

local function handleReflection(data, key: string, list) -- 1 equivalent call inferred from this helper
	assert(data ~= nil, "Must pass NPC object")
	local uid = data.UID
	if data[key] and typeof(data[key]) == "function" then
		if list[1] == "_useself" then
			list[1] = data
		end

		if not data._Destroyed then
			data[key](unpack(list))
		end
	end

	if key == "Destroy" or data._Destroyed then
		dict[data.Model] = nil
		states[uid] = nil
	end
end

local function addToReflectionQueue(uid: string, p: string, list)
	if not byUid[uid] then
		byUid[uid] = {}
	end
	table.insert(byUid[uid], { p, list })
	if not uidSet[uid] then
		uidSet[uid] = true
		local flag = false
		local nPCAddedConnection
		nPCAddedConnection = NPCRegistry.NPCAdded:Connect(function(data)
			if data.UID ~= uid or flag then
				return
			end
			flag = true
			nPCAddedConnection:Disconnect()
			while #byUid[uid] > 0 do
				local v = table.remove(byUid[uid], 1)
				handleReflection(data, v[1], v[2])
			end
			byUid[uid] = nil
			uidSet[uid] = nil
		end)

		task.delay(15, function()
			if flag then
				return
			end
			flag = true
			nPCAddedConnection:Disconnect()
			byUid[uid] = nil
			uidSet[uid] = nil
		end)
	end
end

if isServer then
	local _ServerScriptService = game:GetService("ServerScriptService")
	local zap = require("@game/ServerScriptService/common/zap")

	local playerSet = {}
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		playerSet[player] = nil
	end)
	RequestExistingNPCs:SetServerListener(function(player)
		if not playerSet[player] then
			playerSet[player] = true
			for k, state in statesByUid do
				if state._Destroyed or state.IsDead then
					statesByUid[k] = nil
				else
					CreateMirrorClassEvent:FireClient(player, {
						state._ClassName,
						state.UID,
						state.NoReplicatedModel or state.Model,
						state.InitData,
						{ HP = state.HP, MaxHP = state.MaxHP, ModelAttributes = state.MirroredModelAttributes },
					})
				end
			end
		end
	end)
	task.defer(function()
		local serverTick = 0
		local groupIndex = 0

		while task.wait(0.025) do
			serverTick += 1
			groupIndex = (groupIndex + 1) % 4

			local npcs = {}
			local allNPCs = NPCRegistry:GetAllNPCs()

			for _, allNPC in allNPCs do
				local uid = allNPC.UID
				if uid % 4 == groupIndex and allNPC.HRP and not allNPC.IsCompat then
					npcs[allNPC.UID] = allNPC.HRP.Position
				end
			end

			zap.PositionChangedEvent.FireAll({
				NPCs = npcs,
				ServerTick = serverTick,
				GroupIndex = groupIndex,
			})
		end
	end)
else
	local zap = require("@game/ReplicatedStorage/common/zap")

	local uidSet2 = {}
	CreateMirrorClassEvent:SetClientListener(
		function(list)
			local v, uid, v2, v3 = unpack(list)
			if uidSet2[uid] or NPCRegistry:GetNPC(uid) or byUid2[uid] then
				return
			end
			debug.profilebegin("New mirrored NPC lookup")
			local clientClass = findClientClass(v .. "_Client")

			debug.profileend()
			if clientClass and uid and v2 then
				uidSet2[uid] = true
				local state
				local success, result = xpcall(function()
					local module = require(clientClass)
					state = module.new(v3)
					state.UID = uid
					state:Init(v2)
				end, debug.traceback)
				if not success then
					uidSet2[uid] = nil
					if v2 == true and state and state.Model then
						state.Model:Destroy()
					end
					error(result, 0)
				end

				local item = list[5]
				if item and item.HP ~= nil and item.MaxHP ~= nil then
					state.HP, state.ServerHP, state.MaxHP = item.HP, item.HP, item.MaxHP
					if item.ModelAttributes then
						state:SyncHealthBounds(item.HP, item.MaxHP, item.ModelAttributes)
					end
				end
				if not ClassMirror._Loaded then
					repeat
						task.wait()
					until ClassMirror._Loaded
				end
				uidSet2[uid] = nil
				ClassMirror.PrepareMirror(state, uid)

				NPCRegistry:AddNPC(state)
			end
		end
	)

	local list = ({})
	for i = 0, 20 do
		list[i] = 0
	end

	zap.PositionChangedEvent.On(function(data)
		if data.ServerTick < list[data.GroupIndex] then
			return
		end
		list[data.GroupIndex] = data.ServerTick

		for k, npc in data.NPCs do
			local npc2 = NPCRegistry:GetNPC(k)
			if npc2 and not npc2.IsCompat then
				npc2:ServerUpdate(npc)
			end
		end
	end)

	NPCReflectionEvent:SetClientListener(function(list2)
		local uid, v, list3 = unpack(list2)
		local npc = NPCRegistry:GetNPC(uid) or byUid2[uid]
		if npc then
			handleReflection(npc, v, list3)
		else
			addToReflectionQueue(uid, v, list3)
		end
	end)

	NPCRegistry.NPCRemoved:Connect(function(data)
		local uid = data.UID
		byUid2[uid] = data

		if states[uid] == data then
			handleReflection(data, "Destroy", { "_useself" }) -- inferred equivalent call
		end

		task.delay(60, function()
			if byUid2[uid] == data then
				byUid2[uid] = nil
			end
		end)
	end)

	RequestExistingNPCs:FireServer()
end

function ClassMirror:GetObjs(flag: boolean?)
	local states = {}

	for _, state in states2 do
		if not state._Destroyed and (flag or not state.ExcludeFromObjectives) then
			table.insert(states, state)
		end
	end
	return states
end

function ClassMirror:CompatiblityPatchModel(key, p: string, p2: number)
	local result = CompatibilityPatcher:Create(key, p, p2)
	result.Died:Connect(function()
		task.delay(10, function()
			result.Died:DisconnectAll()
			result.PlayerHurtNPC:DisconnectAll()
			dict[key] = nil
		end)
	end)
	return result
end

CompatibilityPatcher.AddedNPC:Connect(function(p)
	dict[p.Model] = p

	if NPCRegistry:GetNPC(p.UID) ~= p then
		NPCRegistry:AddNPC(p)
	end
end)

function ClassMirror:GetObjFromModel(key)
	return dict[key]
end

function ClassMirror:GetObjFromId(damageUID: number)
	return NPCRegistry:GetNPC(damageUID)
end

function ClassMirror:GetLiveDamagePos(p)
	if not p then
		return nil, false
	end

	local damageUID = p.damageUID
	if damageUID then
		local obj = ClassMirror:GetObjFromId(damageUID)
		local hrp = obj and obj.HRP
		if hrp and hrp.Parent then
			return hrp.Position, true
		end
	end

	return p.damagePos, false
end

function ClassMirror.PrepareMirror(state, key: number?)
	if isServer then
		key = state.UID
		if state.Model then
			states2[key] = state
			if state.Destroyed then
				state.Destroyed:Connect(function()
					if states2[key] == state then
						states2[key] = nil
					end
				end)
			end
			function state.Rollback(player)
				NPCReflectionEvent:FireClient(player, {
					key,
					"Rollback",
					{ "_useself", state.HP },
				})
			end

			function state.ReconcileDamage(player, amount: number, p: string?, p2: number?)
				NPCReflectionEvent:FireClient(player, {
					key,
					"ReconcileDamage",
					{ "_useself", amount, p, p2 },
				})
			end
		end
	else
		dict[state.Model] = state
		states[key] = state
	end
end

function ClassMirror.CreateMirrorMetamethods(self)
	function self.__index(state, key)
		if key == "Init" then
			if isServer then
				return function(...)
					local args = { ... }

					if args[10] and args[10] == "__ParentClass" then
						return self.Init(...)
					end

					args[10] = "__ParentClass"
					local result = self.Init(unpack(args, 1, 10))

					if state._MirrorRegistered then
						return result
					end
					state._MirrorRegistered = true

					NPCRegistry:AddNPC(state)

					ClassMirror.PrepareMirror(state)
					CreateMirrorClassEvent:FireAllClients({
						state._ClassName,
						state.UID,
						state.NoReplicatedModel or state.Model,
						state.InitData,
					})

					local uid = state.UID
					statesByUid[uid] = state
					if state.Destroyed then
						state.Destroyed:Connect(function()
							if statesByUid[uid] == state then
								statesByUid[uid] = nil
							end
						end)
					end
					return result
				end
			end
		elseif key ~= "new" and rawget(state, "_Initialized") and typeof(self[key]) == "function" then
			return function(...)
				local args = { ... }
				if args[1] and args[1] == state then
					args[1] = "_useself"
				end

				local clientClass = findClientClass(state._ClassName .. "_Client")
				if clientClass and require(clientClass)[key] and isServer then
					NPCReflectionEvent:FireAllClients({ state.UID, key, args })
				end

				return self[key](...)
			end
		end

		return self[key]
	end
end

ClassMirror._Loaded = true

return ClassMirror