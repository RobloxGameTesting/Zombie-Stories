local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local statesByCharacter = {}
local hiddenCharacters
local connection
local characterAddedConnection
local heartbeatConnection
local lastNametagController
local set = {}
local isHidden = false

local LobbyWorldCharacterHider = {}

local function ensureHiddenCharacterHolder() -- 2 equivalent calls inferred from this helper
	if hiddenCharacters then
		return hiddenCharacters
	end

	hiddenCharacters = Instance.new("Folder")
	hiddenCharacters.Name = "HiddenCharacters"
	hiddenCharacters.Parent = script
	return hiddenCharacters
end

local function setCharacterDescendantHidden(p, instance, value)
	local property, value2

	if instance:IsA("BasePart") or instance:IsA("Decal") then
		property = "LocalTransparencyModifier"
		value2 = instance.LocalTransparencyModifier
	elseif
		instance:IsA("BillboardGui")
		or instance:IsA("Beam")
		or instance:IsA("Fire")
		or instance:IsA("Highlight")
		or instance:IsA("ParticleEmitter")
		or instance:IsA("Smoke")
		or instance:IsA("Sparkles")
		or instance:IsA("SurfaceGui")
		or instance:IsA("Trail")
	then
		property = "Enabled"
		value2 = instance.Enabled
	else
		return
	end

	if not p.Values[instance] then
		p.Values[instance] = { Property = property, Value = value2 }
	end

	local value3 = p.Values[instance]
	instance[value3.Property] = if value then value3.Property == "LocalTransparencyModifier" and 1 else value3.Value
	if value and (instance:IsA("ParticleEmitter") or instance:IsA("Trail")) then
		instance:Clear()
	end
end

local function sweepLocalCharacter(character, state)
	if statesByCharacter[character] ~= state or not state.Values then
		return
	end

	for _, descendant in ipairs(character:GetDescendants()) do
		setCharacterDescendantHidden(state, descendant, true)
	end
end

local function reassertLocalCharacter(character, state)
	if statesByCharacter[character] ~= state or not state.Values then
		return
	end

	for k in pairs(state.Values) do
		if k.Parent then
			setCharacterDescendantHidden(state, k, true)
		end
	end
end

local function sweepTrackedLocalCharacter() -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	local state = character and statesByCharacter[character]
	if state then
		reassertLocalCharacter(character, state)
	end
end

local function trackCharacter(character)
	if not character or statesByCharacter[character] then
		return
	end

	local isName = character.Name == LocalPlayer.Name
	local state = {
		Parent = character.Parent,
		Values = if isName then {} else nil,
		DescendantConnection = nil,
		DescendantRemovingConnection = nil,
	}
	statesByCharacter[character] = state

	if isName then
		sweepLocalCharacter(character, state)
		state.DescendantConnection = character.DescendantAdded:Connect(function(descendant)
			if statesByCharacter[character] == state then
				setCharacterDescendantHidden(state, descendant, true)
			end
		end)
		state.DescendantRemovingConnection = character.DescendantRemoving:Connect(function(descendant)
			if statesByCharacter[character] == state then
				state.Values[descendant] = nil
			end
		end)
	elseif state.Parent then
		character.Parent = ensureHiddenCharacterHolder() -- inferred equivalent call
	end
end

local function untrackCharacters()
	for k, state in pairs(statesByCharacter) do
		if state.DescendantConnection then
			state.DescendantConnection:Disconnect()
		end
		if state.DescendantRemovingConnection then
			state.DescendantRemovingConnection:Disconnect()
		end
		if state.Values then
			for k2 in pairs(state.Values) do
				if k2.Parent then
					setCharacterDescendantHidden(state, k2, false)
				end
			end
		end

		if k.Parent == hiddenCharacters and state.Parent then
			k.Parent = state.Parent
		end
		statesByCharacter[k] = nil
	end
end

local function hideWorldCharacters()
	workspace:SetAttribute("LobbyWorldCharactersHidden", true)
	ensureHiddenCharacterHolder() -- inferred equivalent call
	for _, playerCharacter in ipairs(CollectionService:GetTagged("PlayerCharacter")) do
		trackCharacter(playerCharacter)
	end
	if LocalPlayer.Character then
		trackCharacter(LocalPlayer.Character)
	end

	connection = CollectionService:GetInstanceAddedSignal("PlayerCharacter"):Connect(trackCharacter)
	characterAddedConnection = LocalPlayer.CharacterAdded:Connect(trackCharacter)
	local elapsed = 0
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.15 then
			return
		end
		elapsed = 0
		sweepTrackedLocalCharacter() -- inferred equivalent call
	end)
	if lastNametagController then
		lastNametagController:SetSuppressed(true)
	end
end

local function showWorldCharacters()
	if connection then
		connection:Disconnect()
		connection = nil
	end
	if characterAddedConnection then
		characterAddedConnection:Disconnect()
		characterAddedConnection = nil
	end
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
	untrackCharacters()
	workspace:SetAttribute("LobbyWorldCharactersHidden", false)
	if lastNametagController then
		lastNametagController:SetSuppressed(false)
	end
end

function LobbyWorldCharacterHider.SetNametagController(nametagController)
	if lastNametagController == nametagController then
		return
	end
	if isHidden and lastNametagController then
		lastNametagController:SetSuppressed(false)
	end
	lastNametagController = nametagController
	if isHidden and lastNametagController then
		lastNametagController:SetSuppressed(true)
	end
end

function LobbyWorldCharacterHider.SetHidden(key, hidden)
	if hidden then
		if set[key] then
			return
		end
		local currentIsHidden = isHidden
		set[key] = true
		if not currentIsHidden then
			isHidden = true
			hideWorldCharacters()
		end
		return
	end

	if not set[key] then
		return
	end
	set[key] = nil
	if next(set) == nil and isHidden then
		isHidden = false
		showWorldCharacters()
	end
end

function LobbyWorldCharacterHider.IsHidden()
	return isHidden
end

return LobbyWorldCharacterHider