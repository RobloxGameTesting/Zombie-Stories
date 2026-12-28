local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local Bin = require(ReplicatedStorage.Packages.Bin)
local bin, fn = Bin()

local currentWallhackHighlight

local function destroyHighlight() -- 2 equivalent calls inferred from this helper
	if currentWallhackHighlight then
		currentWallhackHighlight:Destroy()
		currentWallhackHighlight = nil
	end
end

local function createHighlight(parent) -- 2 equivalent calls inferred from this helper
	destroyHighlight() -- inferred equivalent call

	local wallhackHighlight = Instance.new("Highlight")
	wallhackHighlight.Name = "WallhackHighlight"
	wallhackHighlight.OutlineColor = Color3.fromRGB(255, 0, 0)
	wallhackHighlight.FillTransparency = 1
	wallhackHighlight.Parent = parent
	currentWallhackHighlight = wallhackHighlight
end

local function toggleWallhack()
	local wallhackEnabled = GameState.Data.Variables.WallhackEnabled
	fn()
	destroyHighlight() -- inferred equivalent call

	if not wallhackEnabled then
		return
	end

	local zombieFolder = CollectionService:GetTagged("ZombieFolder")[1]

	if zombieFolder then
		createHighlight(zombieFolder) -- inferred equivalent call
	end

	bin(CollectionService:GetInstanceAddedSignal("ZombieFolder"):Connect(function(instance)
		if GameState.Data.Variables.WallhackEnabled then
			createHighlight(instance) -- inferred equivalent call
		end
	end))
end

task.spawn(function()
	toggleWallhack()
end)

GameState.Signals.Variables.WallhackEnabled:Connect(function(_)
	toggleWallhack()
end)

return {}