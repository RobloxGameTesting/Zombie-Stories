local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local controls = { Visible = true }

local ServerListController = require("../../UI/Controllers/ServerListController")

return {
	fusion = Fusion,
	controls = controls,
	summary = "A wide window with a title and close button.",
	story = function(props)
		local scope = props.scope

		ServerListController.new({
			target = props.target,
			scope = scope,
		})
	end,
}