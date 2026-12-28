local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local currentCharacter
local currentCharacterRoot
local v
local v2
local currentActivePhysBall
local currentChasis
local v3
local now

local LobbyCharacterPin = {}

local function clearPin() -- 2 equivalent calls inferred from this helper
	currentCharacter = nil
	currentCharacterRoot = nil
	v = nil
	v2 = nil
	currentActivePhysBall = nil
	currentChasis = nil
	v3 = nil
	now = nil
end

local function getCharacterRoot(model): Instance? -- 2 equivalent calls inferred from this helper
	if not model or not model:IsA("Model") then
		return nil
	end

	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		return humanoidRootPart
	end

	return nil
end

local function getLocalPlayerController() -- 2 equivalent calls inferred from this helper
	local success, result = pcall(function()
		local common = ReplicatedStorage:FindFirstChild("common")
		local ZS_Framework = common and common:FindFirstChild("ZS_Framework")
		local modules = ZS_Framework and ZS_Framework:FindFirstChild("Modules")
		local controllers = modules and modules:FindFirstChild("Controllers")
		local localPlayerController = controllers and controllers:FindFirstChild("LocalPlayerController")
		if not localPlayerController then
			return nil
		end

		return require(localPlayerController)
	end)

	if success then
		return result
	end
	return nil
end

local function getActivePhysBall() -- 2 equivalent calls inferred from this helper
	local localPlayerController = getLocalPlayerController() -- inferred equivalent call
	local physBall = localPlayerController and localPlayerController.PhysBall
	if physBall and physBall.isActive then
		return physBall
	end
	return nil
end

local function pinActivePhysBall()
	local activePhysBall = getActivePhysBall() -- inferred equivalent call
	local chasis = activePhysBall and activePhysBall.chasis
	if not chasis or not chasis:IsA("BasePart") then
		return
	end

	local anchored = chasis.Anchored
	local success = pcall(function()
		chasis.Anchored = true
	end)
	if success then
		currentActivePhysBall = activePhysBall
		currentChasis = chasis
		v3 = anchored
	end
end

LocalPlayer.CharacterAdded:Connect(function()
	clearPin() -- inferred equivalent call
end)

function LobbyCharacterPin.SetPinned(pinned)
	if pinned then
		if currentCharacter then
			return
		end

		local character = LocalPlayer.Character
		local characterRoot = getCharacterRoot(character) -- inferred equivalent call
		if not characterRoot then
			return
		end

		local success, result = pcall(function()
			return character:GetPivot()
		end)
		if not success then
			return
		end

		local anchored = characterRoot.Anchored
		local success2 = pcall(function()
			characterRoot.Anchored = true
		end)
		if not success2 then
			return
		end

		pinActivePhysBall()

		currentCharacter = character
		currentCharacterRoot = characterRoot
		v = anchored
		v2 = result
		now = os.clock()
		return
	end

	local currentCharacter2 = currentCharacter
	local currentCharacterRoot2 = currentCharacterRoot
	local anchored = v
	local cframe = v2
	local currentActivePhysBall2 = currentActivePhysBall
	local currentChasis2 = currentChasis
	local anchored2 = v3
	local localPlayerController = getLocalPlayerController() -- inferred equivalent call

	local currentTime = now
	clearPin() -- inferred equivalent call

	local isDescendant = currentCharacter2 == LocalPlayer.Character
		and currentCharacter2 ~= nil
		and currentCharacter2.Parent ~= nil
		and currentCharacterRoot2 ~= nil
		and currentCharacterRoot2.Parent ~= nil
		and currentCharacterRoot2:IsDescendantOf(currentCharacter2)

	if isDescendant then
		pcall(function()
			currentCharacterRoot2.Anchored = anchored
		end)

		if
			currentActivePhysBall2
			and currentActivePhysBall2.isActive
			and currentChasis2
			and currentChasis2.Parent
			and currentActivePhysBall2.chasis == currentChasis2
		then
			pcall(function()
				currentChasis2.Anchored = anchored2
			end)
		end
	end

	local v4 = localPlayerController
		and currentTime
		and localPlayerController.LastForceTeleportClock
		and currentTime < localPlayerController.LastForceTeleportClock
	if isDescendant and cframe and not v4 and (currentCharacterRoot2.Position - cframe.Position).Magnitude > 25 then
		pcall(function()
			currentCharacter2:PivotTo(cframe)
		end)
	end

	local characterRoot = getCharacterRoot(LocalPlayer.Character) -- inferred equivalent call
	if characterRoot then
		pcall(function()
			characterRoot.Anchored = false
		end)
	end
	local activePhysBall = getActivePhysBall() -- inferred equivalent call
	local chasis = activePhysBall and activePhysBall.chasis
	if chasis and chasis:IsA("BasePart") then
		pcall(function()
			chasis.Anchored = false
		end)
	end
end

return LobbyCharacterPin