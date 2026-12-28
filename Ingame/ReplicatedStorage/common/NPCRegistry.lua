local common = game.ReplicatedStorage.common
local redEvents = game.ReplicatedStorage.common.RedEvents

local zap

local Signal = require(common.Signal)

local allNPCsByUid = {}

local byUid = {}
local isServer = game:GetService("RunService"):IsServer()

local NPCRegistry = {}
NPCRegistry.NPCAdded = Signal.new()
NPCRegistry.NPCRemoved = Signal.new()

function NPCRegistry:AddNPC(allNPC)
	local uid = allNPC.UID
	if uid ~= nil then
		allNPCsByUid[uid] = allNPC

		NPCRegistry.NPCAdded:Fire(allNPC)
		if not isServer and byUid[uid] then
			byUid[uid] = nil
			NPCRegistry.NPCRemoved:Fire(allNPC)
			allNPCsByUid[uid] = nil
		end
		if isServer then
			local destroyedConnection
			destroyedConnection = allNPC.Destroyed:Connect(function()
				destroyedConnection:Disconnect()
				allNPCsByUid[uid] = nil

				zap.NPCRegistryEvent.FireAll({ Type = "RemoveNPC", UID = uid })
			end)
		end
	end
end

function NPCRegistry:GetNPC(key: number)
	return allNPCsByUid[key]
end

function NPCRegistry:GetAllNPCs()
	return allNPCsByUid
end

function NPCRegistry:DestroyAll()
	for _, allNPC in allNPCsByUid do
		if allNPC.Destroy ~= nil then
			allNPC:Destroy()
		end
	end
end

function NPCRegistry:WaitForNPC(key: number, duration: number?)
	if duration == nil then duration = 99999999 end

	local allNPC = allNPCsByUid[key]
	if allNPC ~= nil then
		return allNPC
	end
	local elapsed = 0
	local allNPC2
	repeat
		elapsed += task.wait(0.1)
		allNPC2 = allNPCsByUid[key]
	until duration <= elapsed or allNPC2 ~= nil
	return allNPC2
end

if isServer then
	local _ServerScriptService = game:GetService("ServerScriptService")
	zap = require("@game/ServerScriptService/common/zap")
end

if not isServer then
	local _ReplicatedStorage = game:GetService("ReplicatedStorage")
	zap = require("@game/ReplicatedStorage/common/zap")

	local function removeNPC(uid: number) -- 1 equivalent call inferred from this helper
		NPCRegistry.NPCRemoved:Fire(allNPCsByUid[uid])
		allNPCsByUid[uid] = nil
	end

	zap.NPCRegistryEvent.On(function(player)
		local uid = player.UID
		if player.Type == "RemoveNPC" then
			if allNPCsByUid[uid] then
				removeNPC(uid) -- inferred equivalent call
			else
				local v = {}
				byUid[uid] = v
				task.delay(60, function()
					if byUid[uid] == v then
						byUid[uid] = nil
					end
				end)
			end
		end
	end)
end

return NPCRegistry