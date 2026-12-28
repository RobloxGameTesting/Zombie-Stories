local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local controls = { Visible = true }

local ArcadeSpectate = require("../../UI/Components/Arcade/ArcadeSpectate")

return {
	fusion = Fusion,
	controls = controls,
	summary = "A wide window with a title and close button.",
	story = function(props)
		local scope = props.scope

		ArcadeSpectate({
			scope = scope,
			target = props.target,
			Spectating = scope:Value("thebigkannye"),
			OnClickLeft = function()
				print("Left click")
			end,
			OnClickRight = function()
				print("Right click")
			end,
			OnClickServerBrowser = function()
				print("Server browser clicked")
			end,
			OnClickLobby = function()
				print("Lobby clicked")
			end,
		})
	end,
}