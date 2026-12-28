local BadgeService = game:GetService("BadgeService")
local EggData = require("./EggData")
local redEvents = game.ReplicatedStorage.common.RedEvents
local EggTouched = require(redEvents.Events.EggTouched)
local EggCollected = require(redEvents.Events.EggCollected)
local Players = game:GetService("Players")

local EasterEventController = {}
EasterEventController.pendingEggs = {}

function EasterEventController:GetEligiblePlayers(key)
	local children = {}
	for _, child in Players:GetChildren() do
		local success, result = pcall(function()
			return BadgeService:UserHasBadgeAsync(child.UserId, EggData.EggConfigs[key].BadgeId)
		end)

		if not success then
			warn("Error while checking if player has badge!")
			return
		end

		if not result then
			table.insert(children, child)
		end
	end

	return children
end

function EasterEventController:RegisterEggTouch(player, chapterId)
	if chapterId ~= "Master" then
		EasterEventController.chapterId = chapterId
	end
	local userId = player.UserId
	EasterEventController.pendingEggs[chapterId] = EasterEventController.pendingEggs[chapterId] or {}
	if EasterEventController.pendingEggs[chapterId][userId] then
		return
	end
	EasterEventController.pendingEggs[chapterId][userId] = true
	print("Server: Player " .. player.Name .. " collected egg for chapter " .. chapterId)
	EggTouched:FireClient(player, chapterId)
end

function EasterEventController:OnChapterCompleted(player)
	if EasterEventController.chapterId == nil then
		EasterEventController.chapterId = "Master"
	end
	local chapterId = EasterEventController.chapterId
	local userId = player.UserId

	local function giveBadge(key)
		if EasterEventController.pendingEggs[key] and EasterEventController.pendingEggs[key][userId] then
			EasterEventController.pendingEggs[key][userId] = nil
			local eggConfig = EggData.EggConfigs[key]
			if eggConfig and eggConfig.BadgeId then
				local success, result = pcall(function()
					BadgeService:AwardBadge(player.UserId, eggConfig.BadgeId)
				end)
				if success then
					print(
						"Server: Awarded badge " .. tostring(eggConfig.BadgeId) .. " for chapter " .. key .. " to "
							.. player.Name
					)
				else
					warn("Server: Error awarding badge for chapter " .. key .. ": " .. tostring(result))
				end
			end
		end
	end

	giveBadge(chapterId)

	if chapterId ~= "Master" then
		giveBadge("Master")
	end
end

EggCollected:SetServerListener(function(player, chapterId)
	EasterEventController:RegisterEggTouch(player, chapterId)
end)

return EasterEventController