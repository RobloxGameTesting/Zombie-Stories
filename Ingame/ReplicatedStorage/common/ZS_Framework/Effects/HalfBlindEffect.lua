local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local NPCRegistry = require("@game/ReplicatedStorage/common/NPCRegistry")
local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)
local PlayerDatabase = require("../Data/PlayerDatabase")

local Bin = require(ReplicatedStorage.Packages.Bin)
local bin, fn = Bin()

local randomValue = math.random(1, 2)

local function toggleHalfblind()
	local halfBlindEnabled = GameState.Data.Variables.HalfBlindEnabled

	fn()

	if halfBlindEnabled then
		local scope = Fusion.scoped(Fusion)

		bin(function()
			scope:doCleanup()
		end)

		scope:New("ScreenGui")({
			Parent = PlayerDatabase.PlayerGui,
			IgnoreGuiInset = true,
			ScreenInsets = Enum.ScreenInsets.None,
			ResetOnSpawn = false,
			DisplayOrder = -10,

			[scope.Children] = {
				scope:New("Frame")({
					Size = UDim2.new(0.5, 0, 1, 0),
					Position = randomValue == 1 and UDim2.new(0, 0, 0, 0) or UDim2.new(0.5, 0, 0, 0),
					BackgroundColor3 = Color3.new(0, 0, 0),
					BackgroundTransparency = 0,
				}),
			},
		})
	end
end

toggleHalfblind()

GameState.Signals.Variables.HalfBlindEnabled:Connect(toggleHalfblind)
return {}