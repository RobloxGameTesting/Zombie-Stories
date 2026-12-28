local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")
local PlayerState = require("@game/ReplicatedStorage/common/PlayerHandler/PlayerState")

local InvisibilityController = {}

local LocalPlayer = Players.LocalPlayer
local connections = {}
local TransparencyUtil

local function setTransparency(instance, localTransparencyModifier: number) -- 2 equivalent calls inferred from this helper
	if instance:IsA("BasePart") or instance:IsA("Decal") then
		instance.LocalTransparencyModifier = localTransparencyModifier
	end
end

local function setModelFaded(instance, invisible: boolean) -- 3 equivalent calls inferred from this helper
	if (connections[instance] ~= nil) == invisible then
		return
	end

	if invisible then
		connections[instance] = instance.DescendantAdded:Connect(function(descendant)
			setTransparency(descendant, 0.6) -- inferred equivalent call
		end)
	else
		connections[instance]:Disconnect()
		connections[instance] = nil
	end

	local localTransparencyModifier = if invisible then 0.6 else 0

	for _, descendant in instance:GetDescendants() do
		setTransparency(descendant, localTransparencyModifier) -- inferred equivalent call
	end
end

local function setLocalCharacterFaded(invisible: boolean) -- 1 equivalent call inferred from this helper
	if not TransparencyUtil then
		local controllers = script.Parent.Parent.Modules.Controllers
		TransparencyUtil = require(controllers.CameraController.CameraUtils.TransparencyUtil)
	end
	TransparencyUtil.MinTransparency = if invisible then 0.6 else 0
	TransparencyUtil:Update()
end

local function isInvisible(p): boolean -- 4 equivalent calls inferred from this helper
	local playerState = p and PlayerHandler:GetPlayerState(p)
	return playerState ~= nil and playerState.Invisible == true
end

local function getWorldWeaponOwner(instance): Player? -- 2 equivalent calls inferred from this helper
	local ownerUserId = instance:GetAttribute("OwnerUserId")
	return if ownerUserId then Players:GetPlayerByUserId(ownerUserId) else nil
end

local function refreshPlayer(player)
	local invisible = isInvisible(player) -- inferred equivalent call
	if player == LocalPlayer then
		setLocalCharacterFaded(invisible) -- inferred equivalent call
		for _, localViewmodel in CollectionService:GetTagged("LocalViewmodel") do
			setModelFaded(localViewmodel, invisible)
		end
		return
	end

	if player.Character then
		setModelFaded(player.Character, invisible)
	end
	for _, worldWeapon in CollectionService:GetTagged("WorldWeapon") do
		if getWorldWeaponOwner(worldWeapon) == player then -- inferred equivalent call
			setModelFaded(worldWeapon, invisible)
		end
	end
end

local function watchState(playerState)
	local player = playerState.Player
	playerState:GetPropertyChangedSignal("Invisible"):Connect(function()
		refreshPlayer(player)
	end)

	if player ~= LocalPlayer then
		player.CharacterAdded:Connect(function(character)
			setModelFaded(character, isInvisible(player)) -- inferred equivalent call
		end)
		player.CharacterRemoving:Connect(function(character)
			setModelFaded(character, false) -- inferred equivalent call
		end)
	end

	if playerState.Invisible then
		refreshPlayer(player)
	end
end

function InvisibilityController.GetFloor(key): number
	return if connections[key] then 0.6 else 0
end

CollectionService:GetInstanceAddedSignal("LocalViewmodel"):Connect(function(instance)
	setModelFaded(instance, isInvisible(LocalPlayer)) -- inferred equivalent call
end)
CollectionService:GetInstanceRemovedSignal("LocalViewmodel"):Connect(function(instance)
	setModelFaded(instance, false) -- inferred equivalent call
end)

CollectionService:GetInstanceAddedSignal("WorldWeapon"):Connect(function(instance)
	setModelFaded(instance, isInvisible(getWorldWeaponOwner(instance))) -- inferred equivalent call
end)
CollectionService:GetInstanceRemovedSignal("WorldWeapon"):Connect(function(instance)
	setModelFaded(instance, false) -- inferred equivalent call
end)

PlayerState.StateAdded:Connect(watchState)
for _, player in Players:GetPlayers() do
	local playerState = PlayerHandler:GetPlayerState(player)
	if playerState then
		watchState(playerState)
	end
end

return InvisibilityController