local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

return function(outerScope)
	local scope = outerScope:innerScope()
	local open = scope:Value(false)
	local title = scope:Value("")
	local text = scope:Value("")
	local v

	local screenGui = scope:New("ScreenGui")({
		Name = "ConfirmationDialog",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		DisplayOrder = 25,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	UIKit.Modal({
		scope = scope,
		Parent = screenGui,
		Name = "SkillTreeConfirmation",
		Open = open,
		Title = title,
		Text = text,
		TextColor = Theme.Menu.TextMuted,
		Size = UDim2.fromOffset(430, 0),
		Buttons = {
			{
				Text = "YES",
				Color = Theme.Menu.Positive,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Play.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Play.Fill,
				GradientColor = Theme.Menu.NavigationColors.Play.Gradient,
				OnClick = function()
					local fn = v
					v = nil
					if fn then
						fn()
					end
				end,
			},
			{
				Text = "NO",
				Color = Theme.Colors.CloseButton,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Cancel.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Cancel.Fill,
				GradientColor = Theme.Menu.NavigationColors.Cancel.Gradient,
				OnClick = function()
					v = nil
				end,
			},
		},
		OnClose = function()
			v = nil
		end,
	})

	local functions = {}
	function functions:show(p: string, p2: string, callback)
		title:set(p)
		text:set(p2)
		v = callback
		open:set(true)
	end
	function functions:destroy()
		scope:doCleanup()
	end
	return functions
end