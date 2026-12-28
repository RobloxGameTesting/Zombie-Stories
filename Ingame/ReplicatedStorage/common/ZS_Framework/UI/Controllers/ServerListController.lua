local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local ServerList = require("../Components/ServerList/ServerList")
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local zap = require("@game/ReplicatedStorage/common/zap")

local PlayerDatabase = require("../../Data/PlayerDatabase")

local ServerListController = {}

local currentServerData
local refreshing
local thread
local joining
local privateServerId
local currentOnExit

local function getTeleportPresenter()
	local zsTeleport = game:GetService("ReplicatedFirst"):FindFirstChild("ZSTeleport")
	local teleportPresenter = zsTeleport and zsTeleport:FindFirstChild("TeleportPresenter")
	if not teleportPresenter or not teleportPresenter:IsA("ModuleScript") then return nil end
	local success, result = pcall(require, teleportPresenter)
	return success and result or nil
end

local function armArcade() -- 2 equivalent calls inferred from this helper
	local teleportPresenter = getTeleportPresenter()
	if teleportPresenter then
		teleportPresenter.Arm("Arcade", { destMode = "Arcade" })
		teleportPresenter.Present()
	end
end

zap.ServerList.On(function(player)
	if currentServerData then
		currentServerData:set(player.Servers)
	end

	if refreshing then
		refreshing:set(false)
		if thread then
			task.cancel(thread)
			thread = nil
		end

		task.delay(3, function()
			if refreshing then
				refreshing:set(false)
			end
		end)
	end
end)

zap.JoinServerResponse.On(function(player)
	PlayerDatabase.Signals.StatusMessage:Fire(player.Message, 0)
	local teleportPresenter = getTeleportPresenter()
	if teleportPresenter then
		teleportPresenter.Dismiss("ServerJoinRejected")
	end

	if joining then
		joining:set(false)
	end
end)

zap.PrivateServerCreated.On(function(player)
	print("Private server created with ID: " .. player.PrivateServerId)

	privateServerId:set(player.PrivateServerId)
end)

function ServerListController.FailedTeleport(): boolean
	local teleportPresenter = getTeleportPresenter()
	if teleportPresenter then teleportPresenter.Dismiss("ServerBrowserFailed") end
	if joining then
		joining:set(false)

		PlayerDatabase.Signals.StatusMessage:Fire("Failed to join server", 0)

		return true
	end

	return false
end

function ServerListController.Close()
	if currentOnExit then
		currentOnExit()
	end
end

function ServerListController.new(p, isLobby: boolean?, callback)
	local scope = p.scope:innerScope(fusion_utils)

	local serverData = scope:Value({})
	refreshing = scope:Value(false)
	joining = scope:Value(false)
	currentServerData = serverData
	privateServerId = scope:Value("")

	local function onRefresh(serverData)
		local v = {}
		serverData:set(v)

		zap.RefreshServers.Fire({ ServerType = "Arcade" })

		if refreshing then
			refreshing:set(true)

			thread = task.delay(10, function()
				if refreshing then
					refreshing:set(false)
				end
			end)
		end
	end

	local function onJoin(serverID: string)
		print("Joining server", serverID)
		armArcade() -- inferred equivalent call

		local found = false
		for _, _ in scope.peek(serverData) do
			found = true
			break
		end

		if not found then
			serverID = ""
		end

		if joining then
			joining:set(true)
		end

		zap.JoinServer.Fire({
			ServerID = serverID,
			ServerType = "Arcade",
		})
	end

	local function onExit(isLobby, callback) -- 1 equivalent call inferred from this helper
		if isLobby then
			callback()
		end
	end

	local function onExit2()
		if currentOnExit == onExit2 then
			currentOnExit = nil
		end
		scope:doCleanup()
		onExit(isLobby, callback) -- inferred equivalent call
	end
	currentOnExit = onExit2

	local function onStartPrivateServer()
		print("Starting private server")

		zap.StartPrivateServer.Fire({ ServerType = "Arcade" })
	end

	local function onJoinPrivateServer()
		armArcade() -- inferred equivalent call
		if joining then
			joining:set(true)
		end

		zap.JoinPrivateServer.Fire({
			ServerType = "Arcade",
			PrivateServerId = scope.peek(privateServerId),
		})
	end

	onRefresh(serverData)

	local serverList = ServerList({
		IsLobby = isLobby,
		OnRefresh = function()
			onRefresh(serverData)
		end,
		OnJoin = onJoin,
		OnExit = onExit2,
		OnJoinPrivateServer = onJoinPrivateServer,
		OnStartPrivateServer = onStartPrivateServer,
		PrivateServerId = privateServerId,
		Joining = joining,
		Refreshing = refreshing,
		ServerData = serverData,
		scope = scope,
		target = p.target,
	})

	return serverList
end

function ServerListController.test()
	local scope = Fusion.scoped(Fusion)
	local screenGui = scope:New("ScreenGui")({
		Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui"),
		Name = "ServerListController",
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	ServerListController.new({
		target = screenGui,
		scope = scope,
	})
end

return ServerListController