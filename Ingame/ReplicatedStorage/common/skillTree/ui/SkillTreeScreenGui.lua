local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)

local Children = Fusion.Children

local SkillsUI = require("./SkillsUI/SkillsUI")

return function(data)
	local scope = data.scope

	local visible = scope:Computed(function(use)
		return use(data.SelectedSkillId) ~= nil
	end)

	return scope:New("ScreenGui")({
		Name = "SkillTreeGui",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = false,
		DisplayOrder = 24,

		[Children] = {
			SkillsUI({
				scope = scope,
				Visible = visible,
				SelectedSkillId = data.SelectedSkillId,
				CurrentRank = data.CurrentRank,
				OnBuy = data.OnBuy,
				OnExit = data.OnExit,
			}),
		},
	})
end