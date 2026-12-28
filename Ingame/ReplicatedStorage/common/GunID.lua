local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local redEvents = game.ReplicatedStorage.common.RedEvents

local isClient = RunService:IsClient()
local isServer = RunService:IsServer()

local GetAttachmentData = require(redEvents.Framework.GetAttachmentData)

local GunID = {}
local dict = {}
local dict2 = {}

local count = 0

function GunID:GenerateUID()
	if isClient then return end
	count += 1
	return count
end

function GunID:RegisterGun(p, key)
	local uid = self:GenerateUID()
	if not dict2[key] then
		dict2[key] = {}
	end
	table.insert(dict2[key], uid)
	dict[tostring(uid)] = p
	return uid
end

function GunID:RetrieveAttachmentData(p, key)
	if isServer then
		return dict[tostring(p)]
	end
	if not dict2[key] then
		dict2[key] = {}
	end

	if not dict[tostring(p)] then
		local success, result = GetAttachmentData:Call(p):Await()
		if success then
			local decoded = if result then HttpService:JSONDecode(result[1]) else {}

			dict[tostring(p)] = decoded
			table.insert(dict2[key], p)
		else
			error("Failed to retrieve attachment data")
		end
	end

	return dict[tostring(p)]
end

function GunID:RemoveGunData(p)
	dict[tostring(p)] = nil
end

function GunID:ReleasePlayerGuns(player)
	local list = dict2[player]
	if not list then
		return
	end
	for _, item in ipairs(list) do
		dict[tostring(item)] = nil
	end
	table.clear(list)
end

if isServer then
	GetAttachmentData:SetCallback(function(_, key)
		if key then
			key = tostring(key)
			return { HttpService:JSONEncode(dict[key]) }
		end
		return nil
	end)

	game.Players.PlayerRemoving:Connect(function(player)
		if dict2[player] then
			GunID:ReleasePlayerGuns(player)
			dict2[player] = nil
		end
	end)
end

return GunID