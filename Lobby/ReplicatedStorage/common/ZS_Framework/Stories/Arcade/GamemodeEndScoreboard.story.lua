local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local controls = { Visible = true }

local GamemodeEndScoreboard = require("../../UI/Components/Arcade/GamemodeEndScoreboard")

return {
	fusion = Fusion,
	controls = controls,
	summary = "A wide window with a title and close button.",
	story = function(state)
		local scope = state.scope

		local image = scope:Value("")
		task.spawn(function()
			image:set(Players:GetUserThumbnailAsync(
				1583746009,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			))
		end)

		state.Players = {
			[1] = {
				Name = "thebigkannye",
				Score = 100,
				Image = image,
			},
			[2] = {
				Name = "thebigkannye2",
				Score = 90,
				Image = image,
			},
			[3] = {
				Name = "thebigkannye3",
				Score = 80,
				Image = image,
			},
			[4] = {
				Name = "thebigkannye4",
				Score = 50,
				Image = image,
			},
			[5] = {
				Name = "thebigkannye5",
				Score = 40,
				Image = image,
			},
			[6] = {
				Name = "thebigkannye5",
				Score = 40,
				Image = image,
			},
			[7] = {
				Name = "thebigkannye5",
				Score = 40,
				Image = image,
			},
			[8] = {
				Name = "thebigkannye5",
				Score = 40,
				Image = image,
			},
		}

		GamemodeEndScoreboard(state)
	end,
}