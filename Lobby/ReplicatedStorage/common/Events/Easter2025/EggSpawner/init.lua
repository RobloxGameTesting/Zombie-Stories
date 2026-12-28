local RunService = game:GetService("RunService")
local EggData = require("./EggData")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local redEvents = ReplicatedStorage.common.RedEvents
local Players = game:GetService("Players")
local Eggs = script.Eggs

local SpawnEgg = require(redEvents.Events.SpawnEgg)
local EggCollected = require(redEvents.Events.EggCollected)

local EggSpawner = {}

function EggSpawner:ChooseRandomPosition(spawnPositions)
	if not spawnPositions or #spawnPositions == 0 then return nil end
	return spawnPositions[math.random(1, #spawnPositions)]
end

if RunService:IsServer() then
	local EasterEventController = require("./EasterEventController")

	function EggSpawner:SpawnEggServer(key)
		local eggConfig = EggData.EggConfigs[key]
		if not eggConfig then
			warn("No egg config found for chapter: " .. key)
			return
		end

		local players = {}
		local data = game.ServerScriptService.common.Data
		local getData = data.Bindables.GetData

		if _G.Difficulty == "Hard" then
			for _, player in game.Players:GetPlayers() do
				local data2 = getData:Invoke(player)
				local count = 0
				for k, _ in EggData.EggConfigs do
					if data2.Stats.UniqueAwards.Easter2025[k] and data2.Stats.UniqueAwards.Easter2025[k] > 0 then
						count += 1
					end
				end

				if count >= 4 then
					table.insert(players, player)
				end
			end
		end

		local randomPosition = EggSpawner:ChooseRandomPosition(eggConfig.SpawnPositions)
		local eligiblePlayers = EasterEventController:GetEligiblePlayers(key)
		SpawnEgg:FireClients(eligiblePlayers, key, randomPosition)
		SpawnEgg:FireClients(players, "Master", randomPosition)
		return randomPosition
	end
end

if RunService:IsClient() then
	local RunService2 = game:GetService("RunService")
	local localPlayer = Players.LocalPlayer
	local _EasterEventClient = require("./EasterEventClient")

	function EggSpawner:SpawnEggLocal(childName, position)
		local eggConfig = EggData.EggConfigs[childName]
		if not eggConfig then
			warn("No egg config found for chapter: " .. childName)
			return
		end

		local clone = Eggs:FindFirstChild(childName):Clone()
		clone.Name = "EasterEgg_" .. childName
		clone.PrimaryPart.Anchored = true
		clone.PrimaryPart.CanCollide = false

		local cframe = CFrame.new(position)
		clone:SetPrimaryPartCFrame(cframe)
		clone.Parent = workspace

		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://9116393424"
		sound.Volume = 2
		sound.Looped = true
		sound.Parent = clone.PrimaryPart
		sound.RollOffMaxDistance = 50
		sound.RollOffMinDistance = 5
		sound.RollOffMode = Enum.RollOffMode.Linear
		sound:Play()

		local primaryPartCFrame = clone:GetPrimaryPartCFrame()

		local elapsed = 0
		local heartbeatConnection
		heartbeatConnection = RunService2.Heartbeat:Connect(function(dt)
			elapsed += dt
			if clone and clone.Parent then
				local y = (math.sin(elapsed * 1.5) + 1) * 0.5 * 2
				clone:SetPrimaryPartCFrame(primaryPartCFrame * CFrame.new(0, y, 0))
			elseif heartbeatConnection then
				heartbeatConnection:Disconnect()
			end
		end)

		local touched = false
		clone.PrimaryPart.Touched:Connect(function(otherPart)
			if touched then return end
			local parent = otherPart.Parent
			local player = Players:GetPlayerFromCharacter(parent)
			if player and player == localPlayer then
				sound:Destroy()
				touched = true
				for _, child in clone:GetChildren() do
					child.Transparency = 1
				end
				if heartbeatConnection then heartbeatConnection:Disconnect() end
				EggCollected:FireServer(childName)
				task.delay(1, function()
					if clone then clone:Destroy() end
				end)
			end
		end)
	end

	SpawnEgg:SetClientListener(function(childName, position)
		EggSpawner:SpawnEggLocal(childName, position)
	end)
end

return EggSpawner