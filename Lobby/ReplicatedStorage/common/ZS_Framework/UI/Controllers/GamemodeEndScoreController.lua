local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local PlayerDatabase = require("../../Data/PlayerDatabase")

local GamemodeEndScoreboard = require("../Components/Arcade/GamemodeEndScoreboard")
local zap = require("@game/ReplicatedStorage/common/zap")

local v

local function closeScoreboard()
	if not v then return end

	local dict = {}

	for k, v2 in v do
		dict[k] = v2
	end

	v = nil

	dict.closeFunction()
	task.wait(10)
	dict.scope:doCleanup()
end

zap.OpenGamemodeEndScoreboard.On(function(player)
	closeScoreboard()

	local scope = Fusion.scoped(Fusion)

	for _, player2 in player.Players do
		player2.Image = scope:Value(player2.Image or "")
		task.spawn(function()
			if scope.peek(player2.Image) == "" then
				local userId = player2.UserId or 1583746009
				if userId <= 0 then
					userId = 1583746009
				end

				player2.Image:set(Players:GetUserThumbnailAsync(
					userId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				))
			end
		end)
	end

	local function playSound(_: string)
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxasset://sounds/action_jump.mp3"

		sound.Volume = 0.5
		sound.Parent = SoundService
		sound.Playing = true

		sound.PlaybackSpeed = math.random(800, 1200) / 1000

		local pitchShiftSoundEffect = Instance.new("PitchShiftSoundEffect")
		pitchShiftSoundEffect.Octave = math.random(700, 850) / 1000
		pitchShiftSoundEffect.Parent = sound

		sound.Ended:Connect(function()
			sound:Destroy()
		end)
	end

	local screenGui = scope:New("ScreenGui")({
		Parent = PlayerDatabase.PlayerGui,
		ScreenInsets = Enum.ScreenInsets.None,
		IgnoreGuiInset = true,
	})

	local _, closeFunction = GamemodeEndScoreboard({
		scope = scope,
		Players = player.Players,
		target = screenGui,
		PlaySound = playSound,
	})

	v = {
		scope = scope,
		closeFunction = closeFunction,
	}
end)

zap.CloseGamemodeEndScoreboard.On(function(_)
	closeScoreboard()
end)

return {}