local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local LobbyMobileRelief = {}

local flag = false
local flag2 = false
local GlobalShadows
local byDescendant = {}
local valuesByKey = {}
local models = {}
local v = 0
local heartbeatConnection
local connection
local connection2
local resolvedQualityTierChangedConnection
local lobbyQualityTiersChangedConnection

local function isLowTier() -- 1 equivalent call inferred from this helper
	local resolvedQualityTier = workspace:GetAttribute("LobbyQualityTiers") == true
		and Players.LocalPlayer:GetAttribute("ResolvedQualityTier")
		or nil

	if resolvedQualityTier == "Low" then
		return true
	elseif resolvedQualityTier == "High" or resolvedQualityTier == "Medium" then
		return false
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function setCharacterHidden(instance, characterHidden)
	local localTransparencyModifier = if characterHidden then 1 else 0

	for _, part in ipairs(instance:GetDescendants()) do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = localTransparencyModifier
		end
	end
end

local function disconnect(connection) -- 6 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function rebuildOrder() -- 2 equivalent calls inferred from this helper
	models = {}
	for model in valuesByKey do
		table.insert(models, model)
	end
end

local function track(instance) -- 1 equivalent call inferred from this helper
	if instance.Name == Players.LocalPlayer.Name then
		return
	end
	if valuesByKey[instance] then
		return
	end
	valuesByKey[instance] = { hidden = false }
	rebuildOrder() -- inferred equivalent call
end

local function untrack(instance)
	local value = valuesByKey[instance]
	if value and value.hidden then
		setCharacterHidden(instance, false)
	end
	valuesByKey[instance] = nil
	rebuildOrder() -- inferred equivalent call
end

local function setReliefIK(reliefIK) -- 2 equivalent calls inferred from this helper
	local values = workspace:FindFirstChild("Values")
	if values then
		values:SetAttribute("LobbyReliefIK", reliefIK == true)
	end
end

local childAddedConnection, childRemovedConnection, descendantAddedConnection
local valuesByKey2 = {}

local function clearSeasonalRelief()
	disconnect(descendantAddedConnection) -- inferred equivalent call
	descendantAddedConnection = nil
	for light, value in valuesByKey2 do
		if light.Parent then
			if light:IsA("Light") then
				light.Shadows = value
			else
				light.Rate = value
			end
		end
	end
	table.clear(valuesByKey2)
end

local function applySeasonalRelief(descendant)
	if valuesByKey2[descendant] ~= nil then
		return
	end
	if descendant:IsA("Light") then
		valuesByKey2[descendant] = descendant.Shadows
		descendant.Shadows = false
	elseif descendant:IsA("ParticleEmitter") and descendant.Parent.Name == "snowEmitter" then
		valuesByKey2[descendant] = descendant.Rate
		descendant.Rate = math.min(100, descendant.Rate)
	end
end

local function bindSeasonalRelief(child)
	if child and child.Name == "Christmas2026Decor" then
		clearSeasonalRelief()
		descendantAddedConnection = child.DescendantAdded:Connect(applySeasonalRelief)
		for _, descendant in child:GetDescendants() do
			applySeasonalRelief(descendant)
		end
	end
end

local function stopRelief()
	if not flag2 then
		return
	end
	flag2 = false
	disconnect(childAddedConnection) -- inferred equivalent call
	disconnect(childRemovedConnection) -- inferred equivalent call
	clearSeasonalRelief()

	if GlobalShadows ~= nil then
		Lighting.GlobalShadows = GlobalShadows
		GlobalShadows = nil
	end
	for atmosphere, v2 in byDescendant do
		if atmosphere.Parent then
			if atmosphere:IsA("Atmosphere") then
				atmosphere.Density = v2
			else
				atmosphere.Enabled = v2
			end
		end
	end
	table.clear(byDescendant)
	setReliefIK(nil) -- inferred equivalent call

	disconnect(heartbeatConnection) -- inferred equivalent call
	disconnect(connection) -- inferred equivalent call
	disconnect(connection2) -- inferred equivalent call
	heartbeatConnection = nil
	connection = nil
	connection2 = nil

	for k, value in valuesByKey do
		if value.hidden then
			setCharacterHidden(k, false)
		end
	end
	valuesByKey = {}
	models = {}
	v = 0
end

local function startRelief()
	if flag2 then
		return
	end
	flag2 = true

	childAddedConnection = workspace.ChildAdded:Connect(bindSeasonalRelief)
	childRemovedConnection = workspace.ChildRemoved:Connect(function(child)
		if child.Name == "Christmas2026Decor" then
			clearSeasonalRelief()
		end
	end)
	bindSeasonalRelief(workspace:FindFirstChild("Christmas2026Decor"))

	GlobalShadows = Lighting.GlobalShadows
	Lighting.GlobalShadows = false
	for _, descendant in Lighting:GetDescendants() do
		if descendant:IsA("PostEffect") and descendant.Name ~= "LobbyMenuBlur" then
			byDescendant[descendant] = descendant.Enabled
			descendant.Enabled = false
		elseif descendant:IsA("Atmosphere") then
			byDescendant[descendant] = descendant.Density
			descendant.Density = 0
		end
	end
	setReliefIK(true) -- inferred equivalent call

	for _, playerCharacter in ipairs(CollectionService:GetTagged("PlayerCharacter")) do
		track(playerCharacter) -- inferred equivalent call
	end

	connection = CollectionService:GetInstanceAddedSignal("PlayerCharacter"):Connect(track)
	connection2 = CollectionService:GetInstanceRemovedSignal("PlayerCharacter"):Connect(untrack)

	heartbeatConnection = RunService.Heartbeat:Connect(function()
		local character = Players.LocalPlayer.Character
		local primaryPart = character and character.PrimaryPart
		if not primaryPart then
			return
		end
		local position = primaryPart.Position

		local len = #models
		if len == 0 then
			return
		end
		for _ = 1, math.min(25, len) do
			v = v % len + 1
			local model = models[v]
			local value = model and valuesByKey[model]
			if value then
				local modelPrimaryPart = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
				if modelPrimaryPart then
					local offset = modelPrimaryPart.Position - position
					local hidden = offset.X * offset.X + offset.Z * offset.Z > 14400
					if hidden ~= value.hidden then
						setCharacterHidden(model, hidden)
						value.hidden = hidden
					end
				end
			end
		end
	end)
end

local function refreshRelief() -- 2 equivalent calls inferred from this helper
	if isLowTier() then -- inferred equivalent call
		startRelief()
	else
		stopRelief()
	end
end

function LobbyMobileRelief:Init()
	if flag then
		refreshRelief() -- inferred equivalent call
		return
	end
	flag = true

	resolvedQualityTierChangedConnection = Players.LocalPlayer
		:GetAttributeChangedSignal("ResolvedQualityTier")
		:Connect(refreshRelief)
	lobbyQualityTiersChangedConnection = workspace:GetAttributeChangedSignal("LobbyQualityTiers"):Connect(refreshRelief)
	refreshRelief() -- inferred equivalent call
end

return LobbyMobileRelief