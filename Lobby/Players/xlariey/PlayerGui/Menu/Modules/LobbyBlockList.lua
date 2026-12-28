local StarterGui = game:GetService("StarterGui")

local LobbyNet = require(script.Parent.LobbyNet)

local LobbyBlockList = {}

local bindableEvent = Instance.new("BindableEvent")
local dict = {}

LobbyBlockList.Changed = bindableEvent.Event

local function getBlockedUserIds()
	local success, core = pcall(StarterGui.GetCore, StarterGui, "GetBlockedUserIds")
	if not success or type(core) ~= "table" then
		return nil
	end
	local result = {}
	for _, value in ipairs(core) do
		if typeof(value) == "number" then
			result[value] = true
		end
	end
	return result
end

local blockedUserIds = getBlockedUserIds()

function LobbyBlockList.isBlocked(key): boolean
	if blockedUserIds == nil then
		blockedUserIds = getBlockedUserIds()
	end
	return blockedUserIds ~= nil and blockedUserIds[key] == true
end

function LobbyBlockList.isRestricted(key): boolean
	return dict[key] == true
end

function LobbyBlockList.promptBlock(player)
	if player then
		pcall(StarterGui.SetCore, StarterGui, "PromptBlockPlayer", player)
	end
end

function LobbyBlockList.promptUnblock(player)
	if player then
		pcall(StarterGui.SetCore, StarterGui, "PromptUnblockPlayer", player)
	end
end

for _, v in ipairs({ "PlayerBlockedEvent", "PlayerUnblockedEvent" }) do
	local success, core = pcall(StarterGui.GetCore, StarterGui, v)

	if success and core and core:IsA("BindableEvent") then
		core.Event:Connect(function()
			blockedUserIds = getBlockedUserIds()
			bindableEvent:Fire()
		end)
	end
end

LobbyNet.onEvent("BlockedInteractions", function(p)
	local userIdSet = {}
	local userIds = type(p) == "table" and p.userIds
	if type(userIds) == "table" then
		for _, userId in ipairs(userIds) do
			if typeof(userId) == "number" then
				userIdSet[userId] = true
			end
		end
	end
	dict = userIdSet
	bindableEvent:Fire()
end)

local blockedUserIds2 = blockedUserIds
if blockedUserIds2 ~= nil then
	local keys = {}
	for key in pairs(blockedUserIds2) do
		table.insert(keys, key)
	end
	LobbyNet.Net:FireServer("LoadBlockedUsers", keys)
end

return LobbyBlockList