local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")

local common = game.ReplicatedStorage.common
local modules = game.ReplicatedStorage.place.Modules
local UIElements = script.Parent.Parent.UIElements
local Leaderboards = UIElements.Leaderboards
local Leaderboard = Leaderboards.Leaderboard
local OpenButton = Leaderboards.OpenButton
local ListFrame = Leaderboard.ListFrame
local ScrollingFrame = ListFrame.ScrollingFrame
local RecordTemplate = ScrollingFrame.RecordTemplate
local MyStatsFrame = Leaderboard.MyStatsFrame
local FilterFrame = Leaderboard.FilterFrame
local TitlesFrame = Leaderboard.TitlesFrame

local redEvents = ReplicatedStorage:WaitForChild("common"):WaitForChild("RedEvents")

local GetLeaderboard = require(redEvents.General.GetLeaderboard)
local GetMyArcadeStats = require(redEvents.General.GetMyArcadeStats)
local MouseModule = require(modules.MouseModule)
local LeaderboardDropdownMenu = require("./LeaderboardDropdownMenu")
local UISounds = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.UISounds)
local GlobalLeaderboardConfig = require("@game/ReplicatedStorage/common/GlobalLeaderboardConfig")

local allArcadeModes = GlobalLeaderboardConfig.GetAllArcadeModes()
local list = { "Easy", "Medium", "Hard", "Nightmare" }
local arcadeStats = {}

for _, allArcadeMode in ipairs(allArcadeModes) do
	arcadeStats[allArcadeMode] = GlobalLeaderboardConfig.GetArcadeStatsForMode(allArcadeMode)
end

table.insert(allArcadeModes, "Arcade")
arcadeStats.Arcade = GlobalLeaderboardConfig.GetArcadeProgressionStats()
local colors = {
	[1] = Color3.fromRGB(146, 144, 0),
	[2] = Color3.fromRGB(146, 146, 146),
	[3] = Color3.fromRGB(148, 82, 0),
}

local dict = {}
local dict2 = {}

local v = "Survival"
local item = list[#list]
local kind = arcadeStats.Survival[1]
local lastText

local flag = false

local LeaderboardLocalHandler = {}

local function prettify(text): (string, number) -- 2 equivalent calls inferred from this helper
	local text2 = text:gsub("(%l)(%u)", "%1 %2")
	return text2:gsub("^%l", string.upper)
end

local function formatTime(seconds): string -- 3 equivalent calls inferred from this helper
	local v = tonumber(seconds) or 0
	local minutes = math.floor(v / 60)
	local seconds2 = math.floor(v % 60)
	return string.format("%02d:%02d", minutes, seconds2)
end

local function createRecordFrame(player)
	local rank = player.Rank
	local userId = player.UserId
	local username = player.Username
	local displayName = player.DisplayName
	local thumbnail = player.Thumbnail
	local text = player.Value

	local recordTemplateClone = RecordTemplate:Clone()
	recordTemplateClone.Parent = RecordTemplate.Parent
	recordTemplateClone.Name = "Record_" .. userId
	recordTemplateClone.LayoutOrder = rank

	local playerFrame = recordTemplateClone.PlayerFrame
	local namesFrame = playerFrame.NamesFrame
	local playerImage = playerFrame.PlayerImage
	local namesFrameDisplayName = namesFrame.DisplayName
	local namesFrameUsername = namesFrame.Username
	local recordTemplateRank = recordTemplateClone.Rank
	local stat = recordTemplateClone.Stat

	recordTemplateRank.Text = "#" .. tostring(rank)
	namesFrameUsername.Text = "@" .. username
	namesFrameDisplayName.Text = displayName
	if kind == "FastestTime" then
		stat.Text = formatTime(text) -- inferred equivalent call
	elseif kind == "PlayTime" then
		stat.Text = tostring(text)
	else
		stat.Text = tostring(text)
	end
	playerImage.Image = thumbnail

	if rank <= 3 then
		recordTemplateClone.BackgroundTransparency = 0
		recordTemplateClone.BackgroundColor3 = colors[rank]
		recordTemplateClone.UIGradient.Transparency = NumberSequence.new(0, 0)
		recordTemplateClone.UIGradient.Enabled = true
	end

	recordTemplateClone.Visible = true
end

local function clearList()
	for _, frame in ipairs(ScrollingFrame:GetChildren()) do
		if frame.Name ~= "RecordTemplate" and frame:IsA("Frame") then
			frame:Destroy()
		end
	end
end

local function safeUpdate()
	local text = string.format("Arcade_%s_%s_%s", v, kind, item)
	local entry = dict[text]

	if entry and tick() - entry.lastFetched < 10 then
		if text == lastText then
			return
		end

		lastText = text

		clearList()

		local rank
		for _, player in ipairs(entry.data) do
			task.defer(function()
				createRecordFrame(player)
			end)
			if player.UserId == LocalPlayer.UserId then
				rank = player.Rank
			end
		end

		if rank then
			MyStatsFrame.Rank.Text = "#" .. tostring(rank)
		else
			MyStatsFrame.Rank.Text = "#100+"
		end
	else
		if entry then
			entry.lastFetched = tick()
		end

		updateLeaderboard()
		updateMyStats()
	end
end

local function pressEffectAndClickEvent(openButton, p, _) -- 1 equivalent call inferred from this helper
	local _ = p or openButton.ZIndex
	local mouseEnterLeaveEvent, v, v2, _, _, v3 = MouseModule.MouseEnterLeaveEvent(openButton)
	v2:Connect(UISounds.Click)

	return v2, nil, mouseEnterLeaveEvent, v, v3
end

local function openLeaderboard() -- 1 equivalent call inferred from this helper
	safeUpdate()
	Leaderboard.Visible = true
end

local function closeLeaderboard() -- 2 equivalent calls inferred from this helper
	Leaderboard.Visible = false
end

function updateLeaderboard()
	GetLeaderboard:Call({ v, kind, item }):After(function(flag, data)
		if not flag then
			warn("Leaderboard fetch failed:", data)
			return
		end

		clearList()

		if #data > 0 then
			local rank
			for _, player in ipairs(data) do
				task.spawn(function()
					createRecordFrame(player)
				end)
				if player.UserId == LocalPlayer.UserId then
					rank = player.Rank
				end
			end

			if rank then
				MyStatsFrame.Rank.Text = "#" .. tostring(rank)
			else
				MyStatsFrame.Rank.Text = "#100+"
			end

			local text = string.format("Arcade_%s_%s_%s", v, kind, item)
			dict[text] = {
				data = data,
				lastFetched = tick(),
			}
		end
	end)
end

function updateMyStats()
	GetMyArcadeStats:Call({ v, kind, item }):After(function(flag, value)
		if flag then
			local text
			if kind == "FastestTime" and value and value > 0 then
				text = formatTime(value) -- inferred equivalent call
			elseif kind == "PlayTime" and value then
				text = formatTime(value) -- inferred equivalent call
			else
				text = tostring(value or 0)
			end

			MyStatsFrame.Stat.Text = text
			local text2 = string.format("Arcade_%s_%s_%s", v, kind, item)
			dict2[text2] = value or 0
		end
	end)
end

function LeaderboardLocalHandler.Init()
	local result = pressEffectAndClickEvent(OpenButton) -- inferred equivalent call
	result:Connect(function()
		if flag then
			closeLeaderboard() -- inferred equivalent call
		else
			openLeaderboard() -- inferred equivalent call
		end

		flag = not flag
	end)

	TitlesFrame.Stat.Text = prettify(kind) -- inferred equivalent call

	LeaderboardDropdownMenu.Init(FilterFrame.ModeButton, allArcadeModes, "Survival", function(key)
		v = key

		LeaderboardDropdownMenu.Init(FilterFrame.StatButton, arcadeStats[key], arcadeStats[key][1], function(p)
			kind = p
			TitlesFrame.Stat.Text = prettify(kind) -- inferred equivalent call
			safeUpdate()
		end)
		safeUpdate()
	end)

	local text = LocalPlayer.UserId < 0 and "Guest" or "@" .. Players:GetNameFromUserIdAsync(LocalPlayer.UserId)

	MyStatsFrame.PlayerFrame.PlayerImage.Image = Players:GetUserThumbnailAsync(
		LocalPlayer.UserId,
		Enum.ThumbnailType.HeadShot,
		Enum.ThumbnailSize.Size60x60
	)
	MyStatsFrame.PlayerFrame.NamesFrame.DisplayName.Text = LocalPlayer and LocalPlayer.DisplayName or ""
	MyStatsFrame.PlayerFrame.NamesFrame.Username.Text = text
end

function LeaderboardLocalHandler.Show()
	OpenButton.Visible = true
end

function LeaderboardLocalHandler.Hide()
	OpenButton.Visible = false
	closeLeaderboard() -- inferred equivalent call
end

-- Functions the bytecode holds but nothing creates:
do
	local guiObject, zIndex, parent, TweenService2 -- captured from code that is gone
	local function unused(a, b)
		local circle = Instance.new("ImageLabel")
		circle.Name = "circle"
		circle.Image = "rbxassetid://4175209485"
		circle.BackgroundTransparency = 1
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.new(0, a - guiObject.AbsolutePosition.X, 0, b - guiObject.AbsolutePosition.Y)
		circle.Size = UDim2.new(0, 0, 0, 0)
		circle.ZIndex = zIndex
		circle.ImageTransparency = 0.75
		circle.Parent = parent

		local v = math.max(guiObject.AbsoluteSize.X, guiObject.AbsoluteSize.Y) * 2.2
		local tween = TweenService2:Create(
			circle,
			TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.new(0, v, 0, v), ImageTransparency = 1 }
		)
		tween.Completed:Connect(function()
			circle:Destroy()
		end)
		tween:Play()
	end
end

return LeaderboardLocalHandler