local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local common = ReplicatedStorage.common
local redEvents = ReplicatedStorage.common.RedEvents
local spawnBoxSerial551236123161233 = workspace:FindFirstChild("SpawnBoxSerial551236123161233")

local Signal = require(common:WaitForChild("Signal"))

local unseatCharacter = require(common:WaitForChild("ZS_Shared"):WaitForChild("Util"):WaitForChild("unseatCharacter"))
local PlayerState = require(script:WaitForChild("PlayerState"))
local module

local isServer = RunService:IsServer()
local UpdateStatusEvent = require(redEvents.Framework.UpdateStatusEvent)
local ForceTeleport = require(redEvents.Framework.ForceTeleport)
local CameraEvent = require(redEvents.Framework.CameraEvent)
local FrameworkEvents = require(redEvents.Framework.FrameworkEvents)
local byPlayer = {}
local players = {}
local modulesByName = {}
local players2 = {}
local player

local PlayerHandler = {}

if isServer then
	local progressionTracker = game:GetService("ServerStorage"):FindFirstChild("common")
		and game:GetService("ServerStorage").common:FindFirstChild("ProgressionTracker")
	if progressionTracker then
		module = require(progressionTracker)
	end

	if spawnBoxSerial551236123161233 then
		player = spawnBoxSerial551236123161233:WaitForChild("FieldLocation").CFrame * CFrame.new(0, 2, 0)
	else
		task.spawn(function()
			local spawnBoxSerial551236123161233_2 = workspace:WaitForChild("SpawnBoxSerial551236123161233", 30)
			local fieldLocation = spawnBoxSerial551236123161233_2
				and spawnBoxSerial551236123161233_2:WaitForChild("FieldLocation", 10)
			if fieldLocation then
				spawnBoxSerial551236123161233 = spawnBoxSerial551236123161233_2
				player = fieldLocation.CFrame * CFrame.new(0, 2, 0)
			else
				warn("[PlayerHandler] SpawnBox/FieldLocation never appeared; dead players cannot be sent to spectate")
			end
		end)
	end
	PhysicsService:RegisterCollisionGroup("NPCRagdoll")
	PhysicsService:RegisterCollisionGroup("NPC")
	PhysicsService:RegisterCollisionGroup("Player")

	PhysicsService:CollisionGroupSetCollidable("Player", "Player", false)
	PhysicsService:CollisionGroupSetCollidable("Player", "NPC", false)
	PhysicsService:CollisionGroupSetCollidable("NPC", "NPC", false)
	PhysicsService:CollisionGroupSetCollidable("NPC", "NPCRagdoll", false)
	PhysicsService:CollisionGroupSetCollidable("Player", "NPCRagdoll", false)

	for _, moduleScript in game.ServerStorage.common.ServerResources.StatusEffects:GetChildren() do
		modulesByName[moduleScript.Name] = require(moduleScript)
	end
end

local function relayLocalHealth(p)
	if rawget(p, "_HealthRelayConnected") then
		return
	end
	rawset(p, "_HealthRelayConnected", true)

	local pending

	local function flush()
		local previousPending = pending
		pending = nil
		if previousPending then
			PlayerHandler.HealthChanged:Fire(previousPending.HP, previousPending.Damage, previousPending.ExtraData)
		end
	end

	local function ensurePending(hp: number) -- 2 equivalent calls inferred from this helper
		if pending then
			pending.HP = hp
		else
			pending = { HP = hp, Damage = 0, FromDamagePacket = false }
			task.defer(flush)
		end
		return pending
	end

	p.HPChanged:Connect(function(hp: number, p: number?)
		local pending = ensurePending(hp) -- inferred equivalent call
		if not pending.FromDamagePacket then
			pending.Damage = math.max((p or hp) - hp, 0)
		end
	end)

	p.Damaged:Connect(function(hp: number, value: number, extraData)
		local pending = ensurePending(hp) -- inferred equivalent call
		if not pending.FromDamagePacket then
			pending.FromDamagePacket = true
			pending.Damage = 0
		end
		pending.Damage += value or 0
		pending.ExtraData = extraData or pending.ExtraData
	end)
end

if not isServer then
	PlayerHandler.HealthChanged = Signal.new()
	PlayerHandler.ReplicatedState = Signal.new()
	PlayerHandler.StatusUpdated = Signal.new()
end

PlayerHandler.PlayerDied = Signal.new()
PlayerHandler.PlayerDowned = Signal.new()

function PlayerHandler.KillPlayer(player)
	local player2 = players[player]
	if not player2 then
		return
	end

	print("PlayerHandler:KillPlayer", player.Name, player2.HP)
	player2.IsDead = true
end

function PlayerHandler:Init()
	if PlayerHandler._Init then
		return
	end

	local function setupPlayerState(player)
		local player2 = player.Player
		players[player2] = player
		if not isServer and player2 == Players.LocalPlayer then
			relayLocalHealth(player)
		end
		players[player2]:GetPropertyChangedSignal("IsDead"):Connect(function(anchored: boolean)
			local character = player2.Character
			if character then
				local primaryPart = character.PrimaryPart
				if primaryPart then
					primaryPart.Anchored = anchored
				end
			end

			if not anchored then
				return
			end

			PlayerHandler.PlayerDied:Fire(player2, players[player2])
			if module and module.RecordPlayerDeath then
				module:RecordPlayerDeath(player2)
			end
		end)
	end

	PlayerState.StateAdded:Connect(setupPlayerState)

	local function PlayerAdded(player2)
		if isServer then
			PlayerState.new(player2)
			players[player2].Died:Connect(function()
				PlayerHandler:Teleport(player2, player)
			end)
			players[player2].Downed:Connect(function()
				PlayerHandler.PlayerDowned:Fire(player2, players[player2])
			end)
			player2.CharacterAdded:Connect(function(_)
				if module then
					module:UniformPlayer(player2, module:GetClass(player2))
				end
			end)
		end
	end

	local function PlayerRemoving(player, p)
		if isServer and PlayerHandler.BeforeRemoval then PlayerHandler.BeforeRemoval(player, p) end
		if players[player] then
			players[player]:Destroy()
		end
		players[player] = nil
		players2[player] = nil
	end

	for _, player2 in game.Players:GetPlayers() do
		PlayerAdded(player2)
	end
	Players.PlayerRemoving:Connect(PlayerRemoving)

	if isServer then
		Players.PlayerAdded:Connect(PlayerAdded)
		require("@game/ServerStorage/common/PhysBall").init()

		FrameworkEvents.RequestPendingTeleport:SetCallback(function(key)
			local player = players2[key]
			players2[key] = nil
			return player
		end)
	end

	PlayerHandler._Init = true
end

function PlayerHandler:Teleport(player, player2, flag: boolean?, callback)
	assert(isServer, "Teleport only available on server")

	local typeName = typeof(player2)
	if typeName ~= "CFrame" and typeName ~= "Vector3" then
		warn(("[PlayerHandler] Teleport for %s ignored: destination was %s"):format(player.Name, typeName))
		return
	end

	if not callback then
		players2[player] = player2
	end

	if workspace.StreamingEnabled and not flag then
		player:RequestStreamAroundAsync(
			if typeof(player2) == "CFrame" then player2.Position else player2,
			5 + player:GetNetworkPing() * 2
		)
	end
	if callback then
		if not callback() then
			return
		end
		players2[player] = player2
	end
	ForceTeleport:FireClient(player, player2)
	local character = player.Character
	if not character then
		return
	end
	unseatCharacter(character)
	character:PivotTo(if typeof(player2) == "CFrame" then player2 else CFrame.new(player2))
end

function PlayerHandler:SetDeadCFrame(deadCFrame: CFrame)
	assert(isServer, "SetDeadCFrame only available on server")
	assert(typeof(deadCFrame) == "CFrame", "SetDeadCFrame requires a CFrame")
	player = deadCFrame
end

function PlayerHandler:GetHealth(key)
	return players[key] and players[key].HP or 100
end

function PlayerHandler:ClearDowned(key)
	assert(isServer, "ClearDowned only available on server")
	local player = players[key]
	if not player then
		return
	end
	local downed = player.StatusEffects.Downed
	if downed then
		downed:Deactivate()
	end
	player.IsDowned = false
	player.BeingRevived = false

	player.InSwanSong = false
	player.SwanSongEndTime = 0
end

function PlayerHandler:RespawnPlayer(player, hp: number?)
	local result = PlayerHandler:WaitForPlayerState(player)
	if result then
		if result.HP == 0 or hp ~= nil then
			result.HP = hp or result.MaxHP * 0.5
		end
		PlayerHandler:ClearDowned(player)
		result.IsDead = false
		result.Invisible = false
	end
end

function PlayerHandler:GetPlayerState(key)
	return players[key]
end

function PlayerHandler:SetDamageFilter(p, callback)
	PlayerState.SetDamageFilter(p, callback)
end

function PlayerHandler:GetPlayerStateProperty(key, key2: string)
	return if players[key] then players[key][key2] else nil
end

function PlayerHandler:SetState(key, key2: string, value)
	if not players[key] then
		return
	end
	players[key][key2] = value
end

function PlayerHandler:SetMaxHP(player, value: number, flag: boolean?)
	local result = PlayerHandler:WaitForPlayerState(player)
	if not result or typeof(value) ~= "number" or value <= 0 then
		return
	end

	result.MaxHP = value
	if flag then
		result.HP = value
	else
		result.HP = math.min(result.HP, value)
	end

	local character = player.Character
	if character then
		local maxHP = character:FindFirstChild("MaxHP")
		local hp = character:FindFirstChild("HP")
		if maxHP and maxHP:IsA("NumberValue") then
			maxHP.Value = value
		end
		if hp and hp:IsA("NumberValue") then
			hp.Value = result.HP
		end
	end

	if _G and _G.plrDictionary and _G.plrDictionary[player] then
		local entry = _G.plrDictionary[player]
		if entry.MaxHealth then
			entry.MaxHealth.Value = value
		end
		if entry.Health then
			entry.Health.Value = result.HP
		end
	end
	player:SetAttribute("Skill_MaxHP", value)
	player:SetAttribute("Skill_CurrentHP", result.HP)
end

function PlayerHandler:UpdateStatBar(_) end

function PlayerHandler:ResetStats(player)
	for k, _ in players[player].StatusEffects do
		players[player].StatusEffects[k] = false
	end

	PlayerHandler:UpdateStatBar(player)
	UpdateStatusEvent:FireClient(player, byPlayer[player])
end

function PlayerHandler:RemoveStatus(key, key2: string)
	if not isServer then
		return
	end
	local player = players[key]
	if player then
		local statusEffects = player.StatusEffects
		if statusEffects then
			statusEffects[key2] = false
		end
	end
end

function PlayerHandler:ApplyStatus(key, key2: string)
	if not isServer then
		return
	end
	local player = players[key]
	if player then
		local statusEffects = player.StatusEffects
		if statusEffects then
			if not statusEffects[key2] then
				statusEffects[key2] = 1
			elseif modulesByName[key2].Stacks then
				statusEffects[key2] += 1
			end
		end
	end
end

function PlayerHandler:WaitForPlayerState(player)
	if not player then
		return nil
	end
	while not players[player] and player.Parent do
		task.wait()
	end
	return players[player]
end

function PlayerHandler:SetCameraControllerEnabled(player, enabled: boolean)
	if isServer then
		CameraEvent:FireClient(player, {
			Type = "SetEnabled",
			Enabled = enabled,
		})
	else
		require(game:GetService("ReplicatedStorage").common.ZS_Framework.Modules.Controllers.CameraController):SetEnabled(
			enabled
		)
	end
end

local function OnUpdate(dt)
	for _, player in pairs(players) do
		player.StatusEffects:Update(dt)

		if player.UpdateSpartanShield then
			player:UpdateSpartanShield(dt)
		end
	end
end

RunService.Heartbeat:Connect(OnUpdate)

PlayerHandler:Init()

return PlayerHandler