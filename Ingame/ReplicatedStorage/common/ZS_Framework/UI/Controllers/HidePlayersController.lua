local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")
local Settings = require("@game/ReplicatedStorage/common/Settings")
local InvisibilityController = require("@game/ReplicatedStorage/common/ZS_Framework/Controllers/InvisibilityController")
local peek = require(game:GetService("ReplicatedStorage").Packages.Fusion).peek

local HidePlayersController = {}

local valuesByKey = {}

local hideNearbyPlayers = peek(Settings.Graphics.HideNearbyPlayers)
local flag = false

local function playerAdded(instance)
	local player = Players:GetPlayerFromCharacter(instance)
	if player == Players.LocalPlayer then
		return
	end

	local playerState = PlayerHandler:GetPlayerState(player)

	valuesByKey[instance] = {
		Character = instance,
		LastDistance = 100,
		LastCheck = os.time(),
		Player = player,
		PlayerState = playerState,
	}

	if not playerState then
		local playerHandlerPlayerState = PlayerHandler:WaitForPlayerState(player)
		if playerHandlerPlayerState then
			valuesByKey[instance].PlayerState = playerHandlerPlayerState
		end
	end
end

local function playerRemoving(instance)
	for _, v in instance:QueryDescendants("BasePart, Decal") do
		v.LocalTransparencyModifier = 0
	end

	valuesByKey[instance] = nil
end

local function weaponAdded(instance) -- 1 equivalent call inferred from this helper
	valuesByKey[instance] = {
		Character = instance,
		LastDistance = 100,
		LastCheck = os.time(),
		Player = nil,
		PlayerState = nil,
	}
end

local function weaponRemoving(instance)
	for _, v in instance:QueryDescendants("BasePart, Decal") do
		v.LocalTransparencyModifier = 0
	end

	valuesByKey[instance] = nil
end

local function makeVisiblePlayers()
	for _, value in valuesByKey do
		local floor = InvisibilityController.GetFloor(value.Character)
		for _, v in value.Character:QueryDescendants("BasePart, Decal") do
			v.LocalTransparencyModifier = floor
		end
	end
end

RunService.Heartbeat:Connect(function()
	local hideNearbyPlayers2 = peek(Settings.Graphics.HideNearbyPlayers)
	local previousHideNearbyPlayers = hideNearbyPlayers

	hideNearbyPlayers = hideNearbyPlayers2

	local character = Players.LocalPlayer.Character
	local primaryPart = character and (character.PrimaryPart or character:FindFirstChild("HumanoidRootPart"))

	if not hideNearbyPlayers2 then
		if previousHideNearbyPlayers then
			makeVisiblePlayers()
		end
		return
	end

	if not primaryPart then
		if flag then
			makeVisiblePlayers()
		end

		flag = false
		return
	end
	flag = true

	for _, value in valuesByKey do
		if not value.Character then
			continue
		end

		local characterPrimaryPart = value.Character.PrimaryPart
		if not characterPrimaryPart then
			continue
		end

		local lastDistance = value.LastDistance
		local distance = (primaryPart.Position - characterPrimaryPart.Position).Magnitude
		value.LastDistance = distance

		if lastDistance < 10 or distance < 10 then
			local localTransparencyModifier
			if distance <= 3 then
				localTransparencyModifier = 1
			elseif distance >= 6 then
				localTransparencyModifier = 0
			else
				localTransparencyModifier = (6 - distance) / 3
			end

			local playerState = PlayerHandler:GetPlayerState(Players.LocalPlayer)
			if playerState and playerState.Properties.IsDowned then
				localTransparencyModifier = 0
			end

			if value.PlayerState and (value.PlayerState.Properties.IsDowned or value.PlayerState.Properties.IsDead) then
				localTransparencyModifier = 0
			end

			localTransparencyModifier = math.max(
				localTransparencyModifier,
				InvisibilityController.GetFloor(value.Character)
			)
			for _, v in value.Character:QueryDescendants("BasePart, Decal") do
				v.LocalTransparencyModifier = localTransparencyModifier
			end
		end
	end
end)

for _, playerCharacter in CollectionService:GetTagged("PlayerCharacter") do
	playerAdded(playerCharacter)
end

CollectionService:GetInstanceAddedSignal("PlayerCharacter"):Connect(playerAdded)
CollectionService:GetInstanceRemovedSignal("PlayerCharacter"):Connect(playerRemoving)

for _, worldWeapon in CollectionService:GetTagged("WorldWeapon") do
	weaponAdded(worldWeapon) -- inferred equivalent call
end

CollectionService:GetInstanceAddedSignal("WorldWeapon"):Connect(weaponAdded)
CollectionService:GetInstanceRemovedSignal("WorldWeapon"):Connect(weaponRemoving)

return HidePlayersController