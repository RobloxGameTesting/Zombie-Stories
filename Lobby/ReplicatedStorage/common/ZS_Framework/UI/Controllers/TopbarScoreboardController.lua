local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local PlayerDatabase = require("../../Data/PlayerDatabase")
local Bin = require(ReplicatedStorage.Packages.Bin)
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local TopBarScoreboard = require("../Components/Gamemodes/TopBarScoreboard")

local TopbarScoreboardController = {}

local v = {}

local function setupScoreboard()
	local scope = Fusion.scoped(Fusion)

	local add, empty = Bin()
	v.Empty = empty
	v.Add = add
	v.scope = scope

	local playerList = scope:Value({})
	local timeLeft = scope:Value(workspace:GetAttribute("TimeLeft") or 0)

	add(workspace:GetAttributeChangedSignal("TimeLeft"):Connect(function()
		timeLeft:set(workspace:GetAttribute("TimeLeft") or 0)
	end))

	scope:New("ScreenGui")({
		Parent = PlayerDatabase.PlayerGui,
		[scope.Children] = {
			TopBarScoreboard({
				PlayerList = playerList,
				TimeLeft = timeLeft,
				scope = scope,
			}),
		},
	})

	local function updateList()
		local currentPlayerList = scope.peek(playerList)
		local localPlayer = Players.LocalPlayer

		local list = {}
		for userId, currentPlayer in pairs(currentPlayerList) do
			table.insert(list, {
				userId = userId,
				score = scope.peek(currentPlayer.Score),
			})
		end

		table.sort(list, function(a, b)
			return a.score > b.score
		end)

		local userIdSet = {}
		for i = 1, math.min(5, #list) do
			local item = list[i]
			userIdSet[item.userId] = true
		end

		if currentPlayerList[localPlayer.UserId] and not userIdSet[localPlayer.UserId] then
			userIdSet[localPlayer.UserId] = true
		end

		for k, currentPlayer in pairs(currentPlayerList) do
			currentPlayer.Visible:set(userIdSet[k] == true)
		end
	end

	local function setupPlayer(player)
		local currentPlayerList = scope.peek(playerList)

		local headshot = scope:Value("")
		local score = scope:Value(0)
		local visible = scope:Value(false)

		currentPlayerList[player.UserId] = {
			Score = score,
			Headshot = headshot,
			Name = scope:Value(string.upper(player.Name)),
			Visible = visible,
			userId = player.UserId,
		}

		playerList:set(currentPlayerList)

		task.spawn(function()
			local userThumbnailAsync = Players:GetUserThumbnailAsync(
				player.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size352x352
			)

			if userThumbnailAsync then
				headshot:set(userThumbnailAsync)
			end
		end)

		local function updatePlayerInfo() -- 1 equivalent call inferred from this helper
			local playerScore = player:GetAttribute("Score")
			score:set(playerScore or 0)
			updateList()
		end

		add(player:GetAttributeChangedSignal("Score"):Connect(updatePlayerInfo))
		updatePlayerInfo() -- inferred equivalent call
	end

	local function removePlayer(player) -- 1 equivalent call inferred from this helper
		local currentPlayerList = scope.peek(playerList)
		currentPlayerList[player.UserId] = nil
		playerList:set(currentPlayerList)
		updateList()
	end

	for _, player in Players:GetPlayers() do
		setupPlayer(player)
	end

	add(Players.PlayerAdded:Connect(function(player)
		setupPlayer(player)
	end))
	add(Players.PlayerRemoving:Connect(function(player)
		removePlayer(player) -- inferred equivalent call
	end))
end

local function takedownScoreboard() -- 1 equivalent call inferred from this helper
	if not v.Empty then
		return
	end
	v.Empty()
	v.scope:doCleanup()
	v = {}
end

if workspace:GetAttribute("TopbarScoreboard") then
	setupScoreboard()
end
workspace:GetAttributeChangedSignal("TopbarScoreboard"):Connect(function()
	if workspace:GetAttribute("TopbarScoreboard") then
		setupScoreboard()
	else
		takedownScoreboard() -- inferred equivalent call
	end
end)

return TopbarScoreboardController