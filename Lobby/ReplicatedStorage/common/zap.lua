--!native
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local buff: buffer
local used: number
local size: number
local inst
local offset: number

local buf: buffer
local sum: number
local v
local index: number

local _ = {
	CFrame.Angles(0, 0, 0),
	CFrame.Angles(math.rad(90), 0, 0),
	CFrame.Angles(0, math.pi, math.pi),
	CFrame.Angles(math.rad(-90), 0, 0),
	CFrame.Angles(0, math.pi, math.rad(90)),
	CFrame.Angles(0, math.rad(90), math.rad(90)),
	CFrame.Angles(0, 0, math.rad(90)),
	CFrame.Angles(0, math.rad(-90), math.rad(90)),
	CFrame.Angles(math.rad(-90), math.rad(-90), 0),
	CFrame.Angles(0, math.rad(-90), 0),
	CFrame.Angles(math.rad(90), math.rad(-90), 0),
	CFrame.Angles(0, math.rad(90), math.pi),
	CFrame.Angles(0, math.rad(-90), math.pi),
	CFrame.Angles(0, math.pi, 0),
	CFrame.Angles(math.rad(-90), -math.pi, 0),
	CFrame.Angles(0, 0, math.pi),
	CFrame.Angles(math.rad(90), math.pi, 0),
	CFrame.Angles(0, 0, math.rad(-90)),
	CFrame.Angles(0, math.rad(-90), math.rad(-90)),
	CFrame.Angles(0, -math.pi, math.rad(-90)),
	CFrame.Angles(0, math.rad(90), math.rad(-90)),
	CFrame.Angles(math.rad(90), math.rad(90), 0),
	CFrame.Angles(0, math.rad(90), 0),
	CFrame.Angles(math.rad(-90), math.rad(90), 0),
}

local function alloc(len: number)
	if used + len > size then
		while used + len > size do
			size *= 2
		end

		local buf = buffer.create(size)
		buffer.copy(buf, 0, buff, 0, used)

		buff = buf
	end

	offset = used
	used += len

	return offset
end

local function read(count: number) -- 175 equivalent calls inferred from this helper
	local previousSum = sum
	sum += count

	return previousSum
end

local function save() -- 1 equivalent call inferred from this helper
	return {
		buff = buff,
		used = used,
		size = size,
		inst = inst,
	}
end

local function load(data) -- 1 equivalent call inferred from this helper
	buff = data.buff
	used = data.used
	size = data.size
	inst = data.inst
end

local function load_empty() -- 2 equivalent calls inferred from this helper
	buff = buffer.create(64)
	used = 0
	size = 64
	inst = {}
end

load_empty() -- inferred equivalent call

local v2 = {}
if not RunService:IsRunning() then
	local function fn() end
	return table.freeze({
		SendEvents = fn,
		InitUser = table.freeze({ On = fn }),
		UpdateValue = table.freeze({ On = fn }),
		RemoveIndex = table.freeze({ On = fn }),
		InsertIndex = table.freeze({ On = fn }),
		InsertKey = table.freeze({ On = fn }),
		RemoveKey = table.freeze({ On = fn }),
		StartSelection = table.freeze({ On = fn }),
		UpdateSelectionTimer = table.freeze({ On = fn }),
		UpdatePlayerSelection = table.freeze({ On = fn }),
		EndSelection = table.freeze({ On = fn }),
		SelectionVote = table.freeze({ Fire = fn }),
		StatusMessage = table.freeze({ On = fn }),
		BannerMessage = table.freeze({ On = fn }),
		AdminAnnouncement = table.freeze({ On = fn }),
		RefreshServers = table.freeze({ Fire = fn }),
		ServerList = table.freeze({ On = fn }),
		JoinServer = table.freeze({ Fire = fn }),
		JoinServerResponse = table.freeze({ On = fn }),
		SetupPodium = table.freeze({ On = fn }),
		TellServerLoaded = table.freeze({ Fire = fn }),
		OpenGamemodeEndScoreboard = table.freeze({ On = fn }),
		CloseGamemodeEndScoreboard = table.freeze({ On = fn }),
		PreloadWeapons = table.freeze({ On = fn }),
		ClearPreloadedWeapons = table.freeze({ On = fn }),
		StartPrivateServer = table.freeze({ Fire = fn }),
		PrivateServerCreated = table.freeze({ On = fn }),
		JoinPrivateServer = table.freeze({ Fire = fn }),
		PositionChangedEvent = table.freeze({ On = fn }),
		UpdateLookAngle = table.freeze({ Fire = fn }),
		LookAngleEvent = table.freeze({ On = fn }),
		NPCRegistryEvent = table.freeze({ On = fn }),
		TogglePointsUIEvent = table.freeze({ On = fn }),
		ToggleSurvivalShopUIEvent = table.freeze({ On = fn }),
		InitSurvivalShopEvent = table.freeze({ On = fn }),
		TriggerSelfExplosionEvent = table.freeze({ Fire = fn }),
		RenderExplosionEvent = table.freeze({ On = fn }),
		Reloading = table.freeze({ Fire = fn }),
		SetGameStateKey = table.freeze({ On = fn }),
		SetGameStateVariable = table.freeze({ On = fn }),
		InitGameState = table.freeze({ On = fn }),
		InitQuests = table.freeze({ On = fn }),
		UpdateQuestCategory = table.freeze({ On = fn }),
		UpdateQuestProgress = table.freeze({ On = fn }),
		ChristmasGiftCollected = table.freeze({ On = fn }),
		FocusDeactivated = table.freeze({ On = fn }),
		InitSkillTree = table.freeze({ On = fn }),
		UpdateSkillRank = table.freeze({ On = fn }),
		RespecSkillTree = table.freeze({ Fire = fn }),
		SyncSkillTreeEconomy = table.freeze({ On = fn }),
		RequestPrestige = table.freeze({ Fire = fn }),
		HitRegClaim = table.freeze({ Fire = fn }),
		RushNpcAttacking = table.freeze({ On = fn }),
		RushNpcParried = table.freeze({ Fire = fn }),
		RushPhaseChanged = table.freeze({ On = fn }),
		RushPtsUpdate = table.freeze({ On = fn }),
		RushVoteState = table.freeze({ On = fn }),
		RushMissionResult = table.freeze({ On = fn }),
		RushBossResult = table.freeze({ On = fn }),
		RushContinueChoice = table.freeze({ Fire = fn }),
		HintSystemMessage = table.freeze({ On = fn }),
		RushShopStock = table.freeze({ On = fn }),
		RushShopSync = table.freeze({ On = fn }),
		RushShopBuy = table.freeze({ Fire = fn }),
		RushShopSell = table.freeze({ Fire = fn }),
		RushShopAction = table.freeze({ Fire = fn }),
		ActivateFocus = table.freeze({ Call = fn }),
	})
end
if RunService:IsServer() then
	error("Cannot use the client module on the server!")
end
local zap = ReplicatedStorage:WaitForChild("ZAP")

local ZAP_RELIABLE = zap:WaitForChild("ZAP_RELIABLE")
assert(ZAP_RELIABLE:IsA("RemoteEvent"), "Expected ZAP_RELIABLE to be a RemoteEvent")

local ZAP_UNRELIABLE_s = { zap:WaitForChild("ZAP_UNRELIABLE_0"), zap:WaitForChild("ZAP_UNRELIABLE_1") }
assert(ZAP_UNRELIABLE_s[1]:IsA("UnreliableRemoteEvent"), "Expected ZAP_UNRELIABLE_0 to be an UnreliableRemoteEvent")
assert(ZAP_UNRELIABLE_s[2]:IsA("UnreliableRemoteEvent"), "Expected ZAP_UNRELIABLE_1 to be an UnreliableRemoteEvent")

local function SendEvents()
	if used ~= 0 then
		local buf = buffer.create(used)
		buffer.copy(buf, 0, buff, 0, used)

		ZAP_RELIABLE:FireServer(buf, inst)

		buff = buffer.create(64)
		used = 0
		size = 64
		table.clear(inst)
	end
end

RunService.Heartbeat:Connect(SendEvents)

local list = table.create(47)
local list2 = table.create(47)
local list3 = table.create(2)
local list4 = table.create(2)
local value = 0
list[0] = {}
list2[0] = {}
list[1] = {}
list2[1] = {}
list[2] = {}
list2[2] = {}
list[3] = {}
list2[3] = {}
list[4] = {}
list2[4] = {}
list[5] = {}
list2[5] = {}
list[6] = {}
list2[6] = {}
list[7] = {}
list2[7] = {}
list[8] = {}
list2[8] = {}
list[9] = {}
list2[9] = {}
list[10] = {}
list2[10] = {}
list[11] = {}
list2[11] = {}
list[12] = {}
list2[12] = {}
list[13] = {}
list2[13] = {}
list[14] = {}
list2[14] = {}
list[15] = {}
list2[15] = {}
list[16] = {}
list2[16] = {}
list[17] = {}
list2[17] = {}
list[18] = {}
list2[18] = {}
list[19] = {}
list2[19] = {}
list[20] = {}
list2[20] = {}
list3[0] = {}
list4[0] = {}
list3[1] = {}
list4[1] = {}
list[21] = {}
list2[21] = {}
list[22] = {}
list2[22] = {}
list[23] = {}
list2[23] = {}
list[24] = {}
list2[24] = {}
list[25] = {}
list2[25] = {}
list[26] = {}
list2[26] = {}
list[27] = {}
list2[27] = {}
list[28] = {}
list2[28] = {}
list[29] = {}
list2[29] = {}
list[30] = {}
list2[30] = {}
list[31] = {}
list2[31] = {}
list[32] = {}
list2[32] = {}
list[33] = {}
list2[33] = {}
list[34] = {}
list2[34] = {}
list[35] = {}
list2[35] = {}
list[36] = {}
list2[36] = {}
list[37] = {}
list2[37] = {}
list[38] = {}
list2[38] = {}
list[39] = {}
list2[39] = {}
list[40] = {}
list2[40] = {}
list[41] = {}
list2[41] = {}
list[42] = {}
list2[42] = {}
list[43] = {}
list2[43] = {}
list[44] = {}
list2[44] = {}
list[45] = {}
list2[45] = {}
list2[46] = table.create(255)
ZAP_RELIABLE.OnClientEvent:Connect(function(buf2, p)
	buf = buf2
	v = p
	sum = 0
	index = 0
	local len = buffer.len(buf2)
	while len > sum do
		local byte = buffer.readu8(buf2, read(1)) -- inferred equivalent call
		if byte == 0 then
			local v3 = ({})
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Data = v[index]
			else
				v3.Data = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.State = v[index]
			else
				v3.State = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Game = v[index]
			else
				v3.Game = nil
			end
			if list[0][1] then
				for _, callback in list[0] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[0], v3)
				if #list2[0] > 64 then
					warn(`[ZAP] {#list2[0]} events in queue for InitUser. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 1 then
			local v3 = ({})
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.value = v[index]
			else
				v3.value = nil
			end
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.path = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if list[1][1] then
				for _, callback in list[1] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[1], v3)
				if #list2[1] > 64 then
					warn(`[ZAP] {#list2[1]} events in queue for UpdateValue. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 2 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.path = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			v3.index = buffer.readi32(buf, read(4)) -- inferred equivalent call
			if list[2][1] then
				for _, callback in list[2] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[2], v3)
				if #list2[2] > 64 then
					warn(`[ZAP] {#list2[2]} events in queue for RemoveIndex. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 3 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.path = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			v3.index = buffer.readi32(buf, read(4)) -- inferred equivalent call
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.value = v[index]
			else
				v3.value = nil
			end
			if list[3][1] then
				for _, callback in list[3] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[3], v3)
				if #list2[3] > 64 then
					warn(`[ZAP] {#list2[3]} events in queue for InsertIndex. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 4 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.path = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.key = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.value = v[index]
			else
				v3.value = nil
			end
			if list[4][1] then
				for _, callback in list[4] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[4], v3)
				if #list2[4] > 64 then
					warn(`[ZAP] {#list2[4]} events in queue for InsertKey. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 5 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.path = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.key = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			if list[5][1] then
				for _, callback in list[5] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[5], v3)
				if #list2[5] > 64 then
					warn(`[ZAP] {#list2[5]} events in queue for RemoveKey. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 6 then
			local v3 = ({})
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Maps = v[index]
			else
				v3.Maps = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Difficulties = v[index]
			else
				v3.Difficulties = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Timer = v[index]
			else
				v3.Timer = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Selections = v[index]
			else
				v3.Selections = nil
			end
			if list[6][1] then
				for _, callback in list[6] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[6], v3)
				if #list2[6] > 64 then
					warn(`[ZAP] {#list2[6]} events in queue for StartSelection. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 7 then
			local v3 = {}
			v3.Timer = buffer.readf64(buf, read(8)) -- inferred equivalent call
			if list[7][1] then
				for _, callback in list[7] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[7], v3)
				if #list2[7] > 64 then
					warn(`[ZAP] {#list2[7]} events in queue for UpdateSelectionTimer. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 8 then
			local v3 = ({})
			v3.PlayerID = buffer.readf64(buf, read(8)) -- inferred equivalent call
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Type = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Value = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			if list[8][1] then
				for _, callback in list[8] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[8], v3)
				if #list2[8] > 64 then
					warn(`[ZAP] {#list2[8]} events in queue for UpdatePlayerSelection. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 9 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Map = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Difficulty = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			if list[9][1] then
				for _, callback in list[9] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[9], v3)
				if #list2[9] > 64 then
					warn(`[ZAP] {#list2[9]} events in queue for EndSelection. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 10 then
			local v3 = ({})
			v3.type = buffer.readu8(buf, read(1)) -- inferred equivalent call
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.message = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if list[10][1] then
				for _, callback in list[10] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[10], v3)
				if #list2[10] > 64 then
					warn(`[ZAP] {#list2[10]} events in queue for StatusMessage. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 11 then
			local v3 = ({})
			v3.type = buffer.readu8(buf, read(1)) -- inferred equivalent call
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.header = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.message = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			if list[11][1] then
				for _, callback in list[11] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[11], v3)
				if #list2[11] > 64 then
					warn(`[ZAP] {#list2[11]} events in queue for BannerMessage. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 12 then
			local v3 = ({})
			v3.userId = buffer.readf64(buf, read(8)) -- inferred equivalent call
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.username = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.message = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			v3.duration = buffer.readf32(buf, read(4)) -- inferred equivalent call
			if list[12][1] then
				for _, callback in list[12] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[12], v3)
				if #list2[12] > 64 then
					warn(`[ZAP] {#list2[12]} events in queue for AdminAnnouncement. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 13 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.ServerType = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Servers = v[index]
			else
				v3.Servers = nil
			end
			if list[13][1] then
				for _, callback in list[13] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[13], v3)
				if #list2[13] > 64 then
					warn(`[ZAP] {#list2[13]} events in queue for ServerList. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 14 then
			local v3 = {}
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Message = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if list[14][1] then
				for _, callback in list[14] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[14], v3)
				if #list2[14] > 64 then
					warn(`[ZAP] {#list2[14]} events in queue for JoinServerResponse. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 15 then
			local v3 = {}
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Players = v[index]
			else
				v3.Players = nil
			end
			if list[15][1] then
				for _, callback in list[15] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[15], v3)
				if #list2[15] > 64 then
					warn(`[ZAP] {#list2[15]} events in queue for SetupPodium. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 16 then
			local v3 = {}
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Players = v[index]
			else
				v3.Players = nil
			end
			if list[16][1] then
				for _, callback in list[16] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[16], v3)
				if #list2[16] > 64 then
					warn(`[ZAP] {#list2[16]} events in queue for OpenGamemodeEndScoreboard. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 17 then
			local entry

			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				entry = v[index]
			else
				entry = nil
			end
			if list[17][1] then
				for _, callback in list[17] do
					task.spawn(callback, entry)
				end
			else
				table.insert(list2[17], entry)
				if #list2[17] > 64 then
					warn(`[ZAP] {#list2[17]} events in queue for CloseGamemodeEndScoreboard. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 18 then
			local v3 = {}
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Weapons = v[index]
			else
				v3.Weapons = nil
			end
			if list[18][1] then
				for _, callback in list[18] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[18], v3)
				if #list2[18] > 64 then
					warn(`[ZAP] {#list2[18]} events in queue for PreloadWeapons. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 19 then
			local entry

			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				entry = v[index]
			else
				entry = nil
			end
			if list[19][1] then
				for _, callback in list[19] do
					task.spawn(callback, entry)
				end
			else
				table.insert(list2[19], entry)
				if #list2[19] > 64 then
					warn(`[ZAP] {#list2[19]} events in queue for ClearPreloadedWeapons. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 20 then
			local v3 = {}
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.PrivateServerId = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if list[20][1] then
				for _, callback in list[20] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[20], v3)
				if #list2[20] > 64 then
					warn(`[ZAP] {#list2[20]} events in queue for PrivateServerCreated. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 21 then
			local v3 = ({})
			v3.UID = buffer.readf64(buf, read(8)) -- inferred equivalent call
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Type = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if list[21][1] then
				for _, callback in list[21] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[21], v3)
				if #list2[21] > 64 then
					warn(`[ZAP] {#list2[21]} events in queue for NPCRegistryEvent. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 22 then
			local v3 = {}
			v3.IsVisible = buffer.readu8(buf, read(1)) == 1 -- inferred equivalent call
			if list[22][1] then
				for _, callback in list[22] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[22], v3)
				if #list2[22] > 64 then
					warn(`[ZAP] {#list2[22]} events in queue for TogglePointsUIEvent. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 23 then
			local v3 = {}
			v3.IsVisible = buffer.readu8(buf, read(1)) == 1 -- inferred equivalent call
			if list[23][1] then
				for _, callback in list[23] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[23], v3)
				if #list2[23] > 64 then
					warn(`[ZAP] {#list2[23]} events in queue for ToggleSurvivalShopUIEvent. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 24 then
			local v3 = {}
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.SurvivalShopItemsInfo = v[index]
			else
				v3.SurvivalShopItemsInfo = nil
			end
			if list[24][1] then
				for _, callback in list[24] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[24], v3)
				if #list2[24] > 64 then
					warn(`[ZAP] {#list2[24]} events in queue for InitSurvivalShopEvent. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 25 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.ExplosionType = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			v3.Position = vector.create(
				buffer.readf32(buf, read(4)), -- inferred equivalent call
				buffer.readf32(buf, read(4)), -- inferred equivalent call
				buffer.readf32(buf, read(4)) -- inferred equivalent call
			)
			v3.BlastRadius = buffer.readf64(buf, read(8)) -- inferred equivalent call
			if list[25][1] then
				for _, callback in list[25] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[25], v3)
				if #list2[25] > 64 then
					warn(`[ZAP] {#list2[25]} events in queue for RenderExplosionEvent. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 26 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Key = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Value = v[index]
			else
				v3.Value = nil
			end
			if list[26][1] then
				for _, callback in list[26] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[26], v3)
				if #list2[26] > 64 then
					warn(`[ZAP] {#list2[26]} events in queue for SetGameStateKey. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 27 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Key = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Value = v[index]
			else
				v3.Value = nil
			end
			if list[27][1] then
				for _, callback in list[27] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[27], v3)
				if #list2[27] > 64 then
					warn(`[ZAP] {#list2[27]} events in queue for SetGameStateVariable. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 28 then
			local entry

			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				entry = v[index]
			else
				entry = nil
			end
			if list[28][1] then
				for _, callback in list[28] do
					task.spawn(callback, entry)
				end
			else
				table.insert(list2[28], entry)
				if #list2[28] > 64 then
					warn(`[ZAP] {#list2[28]} events in queue for InitGameState. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 29 then
			local entry

			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				entry = v[index]
			else
				entry = nil
			end
			if list[29][1] then
				for _, callback in list[29] do
					task.spawn(callback, entry)
				end
			else
				table.insert(list2[29], entry)
				if #list2[29] > 64 then
					warn(`[ZAP] {#list2[29]} events in queue for InitQuests. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 30 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Category = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.Quests = v[index]
			else
				v3.Quests = nil
			end
			if list[30][1] then
				for _, callback in list[30] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[30], v3)
				if #list2[30] > 64 then
					warn(`[ZAP] {#list2[30]} events in queue for UpdateQuestCategory. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 31 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.Category = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.QuestKey = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			v3.Progress = buffer.readf64(buf, read(8)) -- inferred equivalent call
			if list[31][1] then
				for _, callback in list[31] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[31], v3)
				if #list2[31] > 64 then
					warn(`[ZAP] {#list2[31]} events in queue for UpdateQuestProgress. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 32 then
			local v3 = ({})
			index += 1
			v3.Player = v[index]
			assert(v3.Player ~= nil)
			local vector3 = Vector3.new(
				buffer.readf32(buf, read(4)), -- inferred equivalent call
				buffer.readf32(buf, read(4)), -- inferred equivalent call
				buffer.readf32(buf, read(4)) -- inferred equivalent call
			)
			local vector3_2 = Vector3.new(
				buffer.readf32(buf, read(4)), -- inferred equivalent call
				buffer.readf32(buf, read(4)), -- inferred equivalent call
				buffer.readf32(buf, read(4)) -- inferred equivalent call
			)
			local magnitude = vector3_2.Magnitude
			if magnitude ~= 0 then
				v3.Gift = CFrame.fromAxisAngle(vector3_2, magnitude) + vector3
			else
				v3.Gift = CFrame.new(vector3)
			end
			if list[32][1] then
				for _, callback in list[32] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[32], v3)
				if #list2[32] > 64 then
					warn(`[ZAP] {#list2[32]} events in queue for ChristmasGiftCollected. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 33 then
			local v3 = {}
			if list[33][1] then
				for _, callback in list[33] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[33], v3)
				if #list2[33] > 64 then
					warn(`[ZAP] {#list2[33]} events in queue for FocusDeactivated. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 34 then
			local dict = {}
			for _ = 1, buffer.readu16(buf, read(2)) do -- inferred equivalent call
				local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
				local key = buffer.readstring(buf, read(count), count) -- inferred equivalent call
				local v3 = buffer.readi16(buf, read(2)) -- inferred equivalent call
				dict[key] = v3
			end
			if list[34][1] then
				for _, callback in list[34] do
					task.spawn(callback, dict)
				end
			else
				table.insert(list2[34], dict)
				if #list2[34] > 64 then
					warn(`[ZAP] {#list2[34]} events in queue for InitSkillTree. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 35 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.SkillId = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			v3.Rank = buffer.readi16(buf, read(2)) -- inferred equivalent call
			if list[35][1] then
				for _, callback in list[35] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[35], v3)
				if #list2[35] > 64 then
					warn(`[ZAP] {#list2[35]} events in queue for UpdateSkillRank. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 36 then
			local v3 = ({})
			v3.SP = buffer.readi16(buf, read(2)) -- inferred equivalent call
			v3.SPCap = buffer.readi16(buf, read(2)) -- inferred equivalent call
			v3.SPSpent = buffer.readi16(buf, read(2)) -- inferred equivalent call
			v3.XPBar = buffer.readi32(buf, read(4)) -- inferred equivalent call
			v3.DailyEarned = buffer.readi16(buf, read(2)) -- inferred equivalent call
			v3.DailyEarnCap = buffer.readi16(buf, read(2)) -- inferred equivalent call
			v3.PrestigeLevel = buffer.readi16(buf, read(2)) -- inferred equivalent call
			v3.ZBucks = buffer.readi32(buf, read(4)) -- inferred equivalent call
			v3.ZBucksInvested = buffer.readi32(buf, read(4)) -- inferred equivalent call
			if list[36][1] then
				for _, callback in list[36] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[36], v3)
				if #list2[36] > 64 then
					warn(`[ZAP] {#list2[36]} events in queue for SyncSkillTreeEconomy. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 37 then
			local v3 = {}
			v3.entityId = buffer.readu32(buf, read(4)) -- inferred equivalent call
			if list[37][1] then
				for _, callback in list[37] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[37], v3)
				if #list2[37] > 64 then
					warn(`[ZAP] {#list2[37]} events in queue for RushNpcAttacking. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 38 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.phase = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			v3.cycle = buffer.readu8(buf, read(1)) -- inferred equivalent call
			v3.missionIndex = buffer.readu8(buf, read(1)) -- inferred equivalent call
			v3.livesRemaining = buffer.readu8(buf, read(1)) -- inferred equivalent call
			if list[38][1] then
				for _, callback in list[38] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[38], v3)
				if #list2[38] > 64 then
					warn(`[ZAP] {#list2[38]} events in queue for RushPhaseChanged. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 39 then
			local v3 = {}
			v3.pts = buffer.readi32(buf, read(4)) -- inferred equivalent call
			if list[39][1] then
				for _, callback in list[39] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[39], v3)
				if #list2[39] > 64 then
					warn(`[ZAP] {#list2[39]} events in queue for RushPtsUpdate. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 40 then
			local v3 = ({})
			v3.pad1Count = buffer.readu8(buf, read(1)) -- inferred equivalent call
			v3.pad2Count = buffer.readu8(buf, read(1)) -- inferred equivalent call
			v3.pad3Count = buffer.readu8(buf, read(1)) -- inferred equivalent call
			v3.countdown = buffer.readf32(buf, read(4)) -- inferred equivalent call
			v3.isCountingDown = buffer.readu8(buf, read(1)) == 1 -- inferred equivalent call
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.pad1Label = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.pad2Label = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			local count3 = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.pad3Label = buffer.readstring(buf, read(count3), count3) -- inferred equivalent call
			if list[40][1] then
				for _, callback in list[40] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[40], v3)
				if #list2[40] > 64 then
					warn(`[ZAP] {#list2[40]} events in queue for RushVoteState. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 41 then
			local v3 = ({})
			v3.success = buffer.readu8(buf, read(1)) == 1 -- inferred equivalent call
			v3.ptsEarned = buffer.readi32(buf, read(4)) -- inferred equivalent call
			if list[41][1] then
				for _, callback in list[41] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[41], v3)
				if #list2[41] > 64 then
					warn(`[ZAP] {#list2[41]} events in queue for RushMissionResult. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 42 then
			local v3 = ({})
			v3.success = buffer.readu8(buf, read(1)) == 1 -- inferred equivalent call
			v3.zbucksEarned = buffer.readi32(buf, read(4)) -- inferred equivalent call
			if list[42][1] then
				for _, callback in list[42] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[42], v3)
				if #list2[42] > 64 then
					warn(`[ZAP] {#list2[42]} events in queue for RushBossResult. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 43 then
			local v3 = ({})
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call
			v3.message = buffer.readstring(buf, read(count), count) -- inferred equivalent call
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				v3.duration = buffer.readf32(buf, read(4)) -- inferred equivalent call
			else
				v3.duration = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
				v3.key = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			else
				v3.key = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
				v3.kind = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			else
				v3.kind = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
				v3.header = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
			else
				v3.header = nil
			end
			if list[43][1] then
				for _, callback in list[43] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[43], v3)
				if #list2[43] > 64 then
					warn(`[ZAP] {#list2[43]} events in queue for HintSystemMessage. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 44 then
			local v3 = ({})
			v3.primary = {}
			local count = buffer.readu16(buf, read(2)) -- inferred equivalent call

			for i = 1, count do
				local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call
				local v4 = buffer.readstring(buf, read(count2), count2) -- inferred equivalent call
				v3.primary[i] = v4
			end
			v3.secondary = {}
			local count2 = buffer.readu16(buf, read(2)) -- inferred equivalent call

			for i = 1, count2 do
				local count3 = buffer.readu16(buf, read(2)) -- inferred equivalent call
				local v4 = buffer.readstring(buf, read(count3), count3) -- inferred equivalent call
				v3.secondary[i] = v4
			end
			v3.melee = {}
			local count3 = buffer.readu16(buf, read(2)) -- inferred equivalent call

			for i = 1, count3 do
				local count4 = buffer.readu16(buf, read(2)) -- inferred equivalent call
				local v4 = buffer.readstring(buf, read(count4), count4) -- inferred equivalent call
				v3.melee[i] = v4
			end
			if list[44][1] then
				for _, callback in list[44] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[44], v3)
				if #list2[44] > 64 then
					warn(`[ZAP] {#list2[44]} events in queue for RushShopStock. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 45 then
			local v3 = ({})
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.ownedWeapons = v[index]
			else
				v3.ownedWeapons = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.equippedWeapons = v[index]
			else
				v3.equippedWeapons = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.weaponUpgrades = v[index]
			else
				v3.weaponUpgrades = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.purchasedAttachments = v[index]
			else
				v3.purchasedAttachments = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.weaponAttachments = v[index]
			else
				v3.weaponAttachments = nil
			end
			if buffer.readu8(buf, read(1)) == 1 then -- inferred equivalent call
				index += 1
				v3.weaponInvestment = v[index]
			else
				v3.weaponInvestment = nil
			end
			if list[45][1] then
				for _, callback in list[45] do
					task.spawn(callback, v3)
				end
			else
				table.insert(list2[45], v3)
				if #list2[45] > 64 then
					warn(`[ZAP] {#list2[45]} events in queue for RushShopSync. Did you forget to attach a listener?`)
				end
			end
		elseif byte == 46 then
			local byte2 = buffer.readu8(buf, read(1)) -- inferred equivalent call

			local flag = buffer.readu8(buf, read(1)) == 1 -- inferred equivalent call
			local callback = list2[46][byte2]

			if callback then
				task.spawn(callback, flag)
			end
			list2[46][byte2] = nil
		else
			error("Unknown event id")
		end
	end
end)
ZAP_UNRELIABLE_s[1].OnClientEvent:Connect(function(a, b)
	buf = a
	v = b
	sum = 0
	index = 0

	local v3 = ({})
	v3.NPCs = {}
	for _ = 1, buffer.readu16(buf, read(2)) do -- inferred equivalent call
		local key = buffer.readu16(buf, read(2)) -- inferred equivalent call
		local npc = vector.create(
			buffer.readf32(buf, read(4)), -- inferred equivalent call
			buffer.readf32(buf, read(4)), -- inferred equivalent call
			buffer.readf32(buf, read(4)) -- inferred equivalent call
		)
		v3.NPCs[key] = npc
	end
	v3.ServerTick = buffer.readf64(buf, read(8)) -- inferred equivalent call
	v3.GroupIndex = buffer.readu8(buf, read(1)) -- inferred equivalent call
	if list3[0][1] then
		for _, callback in list3[0] do
			task.spawn(callback, v3)
		end
	else
		table.insert(list4[0], v3)
		if #list4[0] > 64 then
			warn(`[ZAP] {#list4[0]} events in queue for PositionChangedEvent. Did you forget to attach a listener?`)
		end
	end
end)
ZAP_UNRELIABLE_s[2].OnClientEvent:Connect(function(a, b)
	buf = a
	v = b
	sum = 0
	index = 0

	local v3 = ({})
	v3.Pitch = buffer.readf32(buf, read(4)) -- inferred equivalent call
	v3.Yaw = buffer.readf32(buf, read(4)) -- inferred equivalent call
	v3.ClientTick = buffer.readf64(buf, read(8)) -- inferred equivalent call
	index += 1
	v3.Player = v[index]
	assert(v3.Player ~= nil)
	if list3[1][1] then
		for _, callback in list3[1] do
			task.spawn(callback, v3)
		end
	else
		table.insert(list4[1], v3)
		if #list4[1] > 64 then
			warn(`[ZAP] {#list4[1]} events in queue for LookAngleEvent. Did you forget to attach a listener?`)
		end
	end
end)
table.freeze(v2)

return {
	SendEvents = SendEvents,
	SelectionVote = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 0)
			local len = #p.Type
			alloc(2)
			buffer.writeu16(buff, offset, len)
			alloc(len)
			buffer.writestring(buff, offset, p.Type, len)
			local len2 = #p.Value
			alloc(2)
			buffer.writeu16(buff, offset, len2)
			alloc(len2)
			buffer.writestring(buff, offset, p.Value, len2)
		end,
	},
	RefreshServers = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 1)
			local len = #p.ServerType
			alloc(2)
			buffer.writeu16(buff, offset, len)
			alloc(len)
			buffer.writestring(buff, offset, p.ServerType, len)
		end,
	},
	JoinServer = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 2)
			local len = #p.ServerType
			alloc(2)
			buffer.writeu16(buff, offset, len)
			alloc(len)
			buffer.writestring(buff, offset, p.ServerType, len)
			local len2 = #p.ServerID
			alloc(2)
			buffer.writeu16(buff, offset, len2)
			alloc(len2)
			buffer.writestring(buff, offset, p.ServerID, len2)
		end,
	},
	TellServerLoaded = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 3)
			if p == nil then
				alloc(1)
				buffer.writeu8(buff, offset, 0)
			else
				alloc(1)
				buffer.writeu8(buff, offset, 1)
				table.insert(inst, p)
			end
		end,
	},
	StartPrivateServer = {
		Fire = function(_)
			alloc(1)
			buffer.writeu8(buff, offset, 4)
		end,
	},
	JoinPrivateServer = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 5)
			local len = #p.PrivateServerId
			alloc(2)
			buffer.writeu16(buff, offset, len)
			alloc(len)
			buffer.writestring(buff, offset, p.PrivateServerId, len)
		end,
	},
	UpdateLookAngle = {
		Fire = function(data)
			local data2 = save() -- inferred equivalent call
			load_empty() -- inferred equivalent call

			alloc(4)
			buffer.writef32(buff, offset, data.Pitch)
			alloc(4)
			buffer.writef32(buff, offset, data.Yaw)
			alloc(8)
			buffer.writef64(buff, offset, data.ClientTick)
			local buf = buffer.create(used)
			buffer.copy(buf, 0, buff, 0, used)
			ZAP_UNRELIABLE_s[1]:FireServer(buf, inst)
			load(data2) -- inferred equivalent call
		end,
	},
	TriggerSelfExplosionEvent = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 6)
			local len = #p.ExplosionType
			alloc(2)
			buffer.writeu16(buff, offset, len)
			alloc(len)
			buffer.writestring(buff, offset, p.ExplosionType, len)
		end,
	},
	Reloading = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 7)
			alloc(2)
			buffer.writeu16(buff, offset, p.Slot)
		end,
	},
	RespecSkillTree = {
		Fire = function(_)
			alloc(1)
			buffer.writeu8(buff, offset, 8)
		end,
	},
	RequestPrestige = {
		Fire = function(_)
			alloc(1)
			buffer.writeu8(buff, offset, 9)
		end,
	},
	HitRegClaim = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 10)
			alloc(1)
			buffer.writeu8(buff, offset, p.moduleId)
			local value = #p.hits
			alloc(2)
			buffer.writeu16(buff, offset, value)
			for i = 1, value do
				local hit = p.hits[i]
				local len = #hit.partName
				alloc(2)
				buffer.writeu16(buff, offset, len)
				alloc(len)
				buffer.writestring(buff, offset, hit.partName, len)
				alloc(4)
				buffer.writef32(buff, offset, hit.hitPos.x)
				alloc(4)
				buffer.writef32(buff, offset, hit.hitPos.y)
				alloc(4)
				buffer.writef32(buff, offset, hit.hitPos.z)
				alloc(4)
				buffer.writef32(buff, offset, hit.origin.x)
				alloc(4)
				buffer.writef32(buff, offset, hit.origin.y)
				alloc(4)
				buffer.writef32(buff, offset, hit.origin.z)
				alloc(4)
				buffer.writeu32(buff, offset, hit.targetId)
				alloc(2)
				buffer.writeu16(buff, offset, hit.bullet)
				if hit.hitPosDiff == nil then
					alloc(1)
					buffer.writeu8(buff, offset, 0)
				else
					alloc(1)
					buffer.writeu8(buff, offset, 1)
					alloc(4)
					buffer.writef32(buff, offset, hit.hitPosDiff.x)
					alloc(4)
					buffer.writef32(buff, offset, hit.hitPosDiff.y)
					alloc(4)
					buffer.writef32(buff, offset, hit.hitPosDiff.z)
				end
			end
		end,
	},
	RushNpcParried = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 11)
			alloc(4)
			buffer.writeu32(buff, offset, p.entityId)
		end,
	},
	RushContinueChoice = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 12)
			alloc(1)
			buffer.writeu8(buff, offset, if p.continueRun then 1 else 0)
		end,
	},
	RushShopBuy = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 13)
			local len = #p.weaponName
			alloc(2)
			buffer.writeu16(buff, offset, len)
			alloc(len)
			buffer.writestring(buff, offset, p.weaponName, len)
		end,
	},
	RushShopSell = {
		Fire = function(p)
			alloc(1)
			buffer.writeu8(buff, offset, 14)
			local len = #p.weaponId
			alloc(2)
			buffer.writeu16(buff, offset, len)
			alloc(len)
			buffer.writestring(buff, offset, p.weaponId, len)
		end,
	},
	RushShopAction = {
		Fire = function(data)
			alloc(1)
			buffer.writeu8(buff, offset, 15)
			local len = #data.action
			alloc(2)
			buffer.writeu16(buff, offset, len)
			alloc(len)
			buffer.writestring(buff, offset, data.action, len)
			local len2 = #data.weaponId
			alloc(2)
			buffer.writeu16(buff, offset, len2)
			alloc(len2)
			buffer.writestring(buff, offset, data.weaponId, len2)
			if data.param == nil then
				alloc(1)
				buffer.writeu8(buff, offset, 0)
			else
				alloc(1)
				buffer.writeu8(buff, offset, 1)
				local len3 = #data.param
				alloc(2)
				buffer.writeu16(buff, offset, len3)
				alloc(len3)
				buffer.writestring(buff, offset, data.param, len3)
			end
			if data.cost == nil then
				alloc(1)
				buffer.writeu8(buff, offset, 0)
			else
				alloc(1)
				buffer.writeu8(buff, offset, 1)
				alloc(4)
				buffer.writei32(buff, offset, data.cost)
			end
		end,
	},
	InitUser = {
		On = function(callback)
			table.insert(list[0], callback)
			for _, v in list2[0] do
				task.spawn(callback, v)
			end
			list2[0] = {}
			return function()
				table.remove(list[0], table.find(list[0], callback))
			end
		end,
	},
	UpdateValue = {
		On = function(callback)
			table.insert(list[1], callback)
			for _, v in list2[1] do
				task.spawn(callback, v)
			end
			list2[1] = {}
			return function()
				table.remove(list[1], table.find(list[1], callback))
			end
		end,
	},
	RemoveIndex = {
		On = function(callback)
			table.insert(list[2], callback)
			for _, v in list2[2] do
				task.spawn(callback, v)
			end
			list2[2] = {}
			return function()
				table.remove(list[2], table.find(list[2], callback))
			end
		end,
	},
	InsertIndex = {
		On = function(callback)
			table.insert(list[3], callback)
			for _, v in list2[3] do
				task.spawn(callback, v)
			end
			list2[3] = {}
			return function()
				table.remove(list[3], table.find(list[3], callback))
			end
		end,
	},
	InsertKey = {
		On = function(callback)
			table.insert(list[4], callback)
			for _, v in list2[4] do
				task.spawn(callback, v)
			end
			list2[4] = {}
			return function()
				table.remove(list[4], table.find(list[4], callback))
			end
		end,
	},
	RemoveKey = {
		On = function(callback)
			table.insert(list[5], callback)
			for _, v in list2[5] do
				task.spawn(callback, v)
			end
			list2[5] = {}
			return function()
				table.remove(list[5], table.find(list[5], callback))
			end
		end,
	},
	StartSelection = {
		On = function(callback)
			table.insert(list[6], callback)
			for _, v in list2[6] do
				task.spawn(callback, v)
			end
			list2[6] = {}
			return function()
				table.remove(list[6], table.find(list[6], callback))
			end
		end,
	},
	UpdateSelectionTimer = {
		On = function(callback)
			table.insert(list[7], callback)
			for _, v in list2[7] do
				task.spawn(callback, v)
			end
			list2[7] = {}
			return function()
				table.remove(list[7], table.find(list[7], callback))
			end
		end,
	},
	UpdatePlayerSelection = {
		On = function(callback)
			table.insert(list[8], callback)
			for _, v in list2[8] do
				task.spawn(callback, v)
			end
			list2[8] = {}
			return function()
				table.remove(list[8], table.find(list[8], callback))
			end
		end,
	},
	EndSelection = {
		On = function(callback)
			table.insert(list[9], callback)
			for _, v in list2[9] do
				task.spawn(callback, v)
			end
			list2[9] = {}
			return function()
				table.remove(list[9], table.find(list[9], callback))
			end
		end,
	},
	StatusMessage = {
		On = function(callback)
			table.insert(list[10], callback)
			for _, v in list2[10] do
				task.spawn(callback, v)
			end
			list2[10] = {}
			return function()
				table.remove(list[10], table.find(list[10], callback))
			end
		end,
	},
	BannerMessage = {
		On = function(callback)
			table.insert(list[11], callback)
			for _, v in list2[11] do
				task.spawn(callback, v)
			end
			list2[11] = {}
			return function()
				table.remove(list[11], table.find(list[11], callback))
			end
		end,
	},
	AdminAnnouncement = {
		On = function(callback)
			table.insert(list[12], callback)
			for _, v in list2[12] do
				task.spawn(callback, v)
			end
			list2[12] = {}
			return function()
				table.remove(list[12], table.find(list[12], callback))
			end
		end,
	},
	ServerList = {
		On = function(callback)
			table.insert(list[13], callback)
			for _, v in list2[13] do
				task.spawn(callback, v)
			end
			list2[13] = {}
			return function()
				table.remove(list[13], table.find(list[13], callback))
			end
		end,
	},
	JoinServerResponse = {
		On = function(callback)
			table.insert(list[14], callback)
			for _, v in list2[14] do
				task.spawn(callback, v)
			end
			list2[14] = {}
			return function()
				table.remove(list[14], table.find(list[14], callback))
			end
		end,
	},
	SetupPodium = {
		On = function(callback)
			table.insert(list[15], callback)
			for _, v in list2[15] do
				task.spawn(callback, v)
			end
			list2[15] = {}
			return function()
				table.remove(list[15], table.find(list[15], callback))
			end
		end,
	},
	OpenGamemodeEndScoreboard = {
		On = function(callback)
			table.insert(list[16], callback)
			for _, v in list2[16] do
				task.spawn(callback, v)
			end
			list2[16] = {}
			return function()
				table.remove(list[16], table.find(list[16], callback))
			end
		end,
	},
	CloseGamemodeEndScoreboard = {
		On = function(callback)
			table.insert(list[17], callback)
			for _, v in list2[17] do
				task.spawn(callback, v)
			end
			list2[17] = {}
			return function()
				table.remove(list[17], table.find(list[17], callback))
			end
		end,
	},
	PreloadWeapons = {
		On = function(callback)
			table.insert(list[18], callback)
			for _, v in list2[18] do
				task.spawn(callback, v)
			end
			list2[18] = {}
			return function()
				table.remove(list[18], table.find(list[18], callback))
			end
		end,
	},
	ClearPreloadedWeapons = {
		On = function(callback)
			table.insert(list[19], callback)
			for _, v in list2[19] do
				task.spawn(callback, v)
			end
			list2[19] = {}
			return function()
				table.remove(list[19], table.find(list[19], callback))
			end
		end,
	},
	PrivateServerCreated = {
		On = function(callback)
			table.insert(list[20], callback)
			for _, v in list2[20] do
				task.spawn(callback, v)
			end
			list2[20] = {}
			return function()
				table.remove(list[20], table.find(list[20], callback))
			end
		end,
	},
	PositionChangedEvent = {
		On = function(callback)
			table.insert(list3[0], callback)
			for _, v in list4[0] do
				task.spawn(callback, v)
			end
			list4[0] = {}
			return function()
				table.remove(list3[0], table.find(list3[0], callback))
			end
		end,
	},
	LookAngleEvent = {
		On = function(callback)
			table.insert(list3[1], callback)
			for _, v in list4[1] do
				task.spawn(callback, v)
			end
			list4[1] = {}
			return function()
				table.remove(list3[1], table.find(list3[1], callback))
			end
		end,
	},
	NPCRegistryEvent = {
		On = function(callback)
			table.insert(list[21], callback)
			for _, v in list2[21] do
				task.spawn(callback, v)
			end
			list2[21] = {}
			return function()
				table.remove(list[21], table.find(list[21], callback))
			end
		end,
	},
	TogglePointsUIEvent = {
		On = function(callback)
			table.insert(list[22], callback)
			for _, v in list2[22] do
				task.spawn(callback, v)
			end
			list2[22] = {}
			return function()
				table.remove(list[22], table.find(list[22], callback))
			end
		end,
	},
	ToggleSurvivalShopUIEvent = {
		On = function(callback)
			table.insert(list[23], callback)
			for _, v in list2[23] do
				task.spawn(callback, v)
			end
			list2[23] = {}
			return function()
				table.remove(list[23], table.find(list[23], callback))
			end
		end,
	},
	InitSurvivalShopEvent = {
		On = function(callback)
			table.insert(list[24], callback)
			for _, v in list2[24] do
				task.spawn(callback, v)
			end
			list2[24] = {}
			return function()
				table.remove(list[24], table.find(list[24], callback))
			end
		end,
	},
	RenderExplosionEvent = {
		On = function(callback)
			table.insert(list[25], callback)
			for _, v in list2[25] do
				task.spawn(callback, v)
			end
			list2[25] = {}
			return function()
				table.remove(list[25], table.find(list[25], callback))
			end
		end,
	},
	SetGameStateKey = {
		On = function(callback)
			table.insert(list[26], callback)
			for _, v in list2[26] do
				task.spawn(callback, v)
			end
			list2[26] = {}
			return function()
				table.remove(list[26], table.find(list[26], callback))
			end
		end,
	},
	SetGameStateVariable = {
		On = function(callback)
			table.insert(list[27], callback)
			for _, v in list2[27] do
				task.spawn(callback, v)
			end
			list2[27] = {}
			return function()
				table.remove(list[27], table.find(list[27], callback))
			end
		end,
	},
	InitGameState = {
		On = function(callback)
			table.insert(list[28], callback)
			for _, v in list2[28] do
				task.spawn(callback, v)
			end
			list2[28] = {}
			return function()
				table.remove(list[28], table.find(list[28], callback))
			end
		end,
	},
	InitQuests = {
		On = function(callback)
			table.insert(list[29], callback)
			for _, v in list2[29] do
				task.spawn(callback, v)
			end
			list2[29] = {}
			return function()
				table.remove(list[29], table.find(list[29], callback))
			end
		end,
	},
	UpdateQuestCategory = {
		On = function(callback)
			table.insert(list[30], callback)
			for _, v in list2[30] do
				task.spawn(callback, v)
			end
			list2[30] = {}
			return function()
				table.remove(list[30], table.find(list[30], callback))
			end
		end,
	},
	UpdateQuestProgress = {
		On = function(callback)
			table.insert(list[31], callback)
			for _, v in list2[31] do
				task.spawn(callback, v)
			end
			list2[31] = {}
			return function()
				table.remove(list[31], table.find(list[31], callback))
			end
		end,
	},
	ChristmasGiftCollected = {
		On = function(callback)
			table.insert(list[32], callback)
			for _, v in list2[32] do
				task.spawn(callback, v)
			end
			list2[32] = {}
			return function()
				table.remove(list[32], table.find(list[32], callback))
			end
		end,
	},
	FocusDeactivated = {
		On = function(callback)
			table.insert(list[33], callback)
			for _, v in list2[33] do
				task.spawn(callback, v)
			end
			list2[33] = {}
			return function()
				table.remove(list[33], table.find(list[33], callback))
			end
		end,
	},
	InitSkillTree = {
		On = function(callback)
			table.insert(list[34], callback)
			for _, v in list2[34] do
				task.spawn(callback, v)
			end
			list2[34] = {}
			return function()
				table.remove(list[34], table.find(list[34], callback))
			end
		end,
	},
	UpdateSkillRank = {
		On = function(callback)
			table.insert(list[35], callback)
			for _, v in list2[35] do
				task.spawn(callback, v)
			end
			list2[35] = {}
			return function()
				table.remove(list[35], table.find(list[35], callback))
			end
		end,
	},
	SyncSkillTreeEconomy = {
		On = function(callback)
			table.insert(list[36], callback)
			for _, v in list2[36] do
				task.spawn(callback, v)
			end
			list2[36] = {}
			return function()
				table.remove(list[36], table.find(list[36], callback))
			end
		end,
	},
	RushNpcAttacking = {
		On = function(callback)
			table.insert(list[37], callback)
			for _, v in list2[37] do
				task.spawn(callback, v)
			end
			list2[37] = {}
			return function()
				table.remove(list[37], table.find(list[37], callback))
			end
		end,
	},
	RushPhaseChanged = {
		On = function(callback)
			table.insert(list[38], callback)
			for _, v in list2[38] do
				task.spawn(callback, v)
			end
			list2[38] = {}
			return function()
				table.remove(list[38], table.find(list[38], callback))
			end
		end,
	},
	RushPtsUpdate = {
		On = function(callback)
			table.insert(list[39], callback)
			for _, v in list2[39] do
				task.spawn(callback, v)
			end
			list2[39] = {}
			return function()
				table.remove(list[39], table.find(list[39], callback))
			end
		end,
	},
	RushVoteState = {
		On = function(callback)
			table.insert(list[40], callback)
			for _, v in list2[40] do
				task.spawn(callback, v)
			end
			list2[40] = {}
			return function()
				table.remove(list[40], table.find(list[40], callback))
			end
		end,
	},
	RushMissionResult = {
		On = function(callback)
			table.insert(list[41], callback)
			for _, v in list2[41] do
				task.spawn(callback, v)
			end
			list2[41] = {}
			return function()
				table.remove(list[41], table.find(list[41], callback))
			end
		end,
	},
	RushBossResult = {
		On = function(callback)
			table.insert(list[42], callback)
			for _, v in list2[42] do
				task.spawn(callback, v)
			end
			list2[42] = {}
			return function()
				table.remove(list[42], table.find(list[42], callback))
			end
		end,
	},
	HintSystemMessage = {
		On = function(callback)
			table.insert(list[43], callback)
			for _, v in list2[43] do
				task.spawn(callback, v)
			end
			list2[43] = {}
			return function()
				table.remove(list[43], table.find(list[43], callback))
			end
		end,
	},
	RushShopStock = {
		On = function(callback)
			table.insert(list[44], callback)
			for _, v in list2[44] do
				task.spawn(callback, v)
			end
			list2[44] = {}
			return function()
				table.remove(list[44], table.find(list[44], callback))
			end
		end,
	},
	RushShopSync = {
		On = function(callback)
			table.insert(list[45], callback)
			for _, v in list2[45] do
				task.spawn(callback, v)
			end
			list2[45] = {}
			return function()
				table.remove(list[45], table.find(list[45], callback))
			end
		end,
	},
	ActivateFocus = {
		Call = function()
			alloc(1)
			buffer.writeu8(buff, offset, 16)
			value += 1
			value %= 256
			if list2[46][value] then
				value -= 1
				error("Zap has more than 256 calls awaiting a response, and therefore this packet has been dropped")
			end
			alloc(1)
			buffer.writeu8(buff, offset, value)
			list2[46][value] = coroutine.running()
			return coroutine.yield()
		end,
	},
}