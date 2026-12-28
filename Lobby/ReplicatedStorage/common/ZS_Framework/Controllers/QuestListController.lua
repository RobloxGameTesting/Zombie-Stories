local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local ZS_Framework = game:GetService("ReplicatedStorage").common.ZS_Framework

local PlayerDatabase = require(ZS_Framework:WaitForChild("Data"):WaitForChild("PlayerDatabase"))

local zap = require("@game/ReplicatedStorage/common/zap")

zap.InitQuests.On(function(questList)
	for k, quest in questList do
		if k == "Daily" then
			quest.LayoutOrder = 1
		elseif k == "Weekly" then
			quest.LayoutOrder = 2
		elseif k == "Monthly" then
			quest.LayoutOrder = 3
		else
			quest.LayoutOrder = 100
		end
	end

	PlayerDatabase.QuestList = questList
end)

zap.UpdateQuestCategory.On(function(player)
	PlayerDatabase.QuestList[player.Category] = player.Quests

	local layoutOrder = 10
	if player.Category == "Daily" then
		layoutOrder = 1
	elseif player.Category == "Weekly" then
		layoutOrder = 2
	elseif player.Category == "Monthly" then
		layoutOrder = 3
	end

	PlayerDatabase.QuestList[player.Category].LayoutOrder = layoutOrder
end)

zap.UpdateQuestProgress.On(function(data)
	local quest = PlayerDatabase.QuestList[data.Category]
	if not quest then
		return
	end

	local item = quest.List[data.QuestKey]
	if not item then
		return
	end

	item.Progress.Current = data.Progress

	if item.Progress.Current >= item.Progress.Goal then
		item.IsCompleted = true
		PlayerDatabase.Signals.BannerMessage:Fire(data.Category .. " Quest Completed!", item.Title, 1)
	end
end)

return {}