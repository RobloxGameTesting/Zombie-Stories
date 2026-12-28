local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LobbyUIFlags = require(script.Parent:WaitForChild("LobbyUIFlags"))

local LobbyLockerHighlightController = {}

local color = Color3.fromRGB(123, 214, 255)

local color2 = Color3.fromRGB(196, 238, 255)

local LocalPlayer = Players.LocalPlayer
local debounce = false
local lobbyLockerOwned
local renderSteppedConnection
local lobbyLockerIndexChangedConnection
local connection
local connection2
local lastModel
local foundLockerPosition
local elapsed = 0

local function disconnect(connection) -- 4 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function setEnabled(enabled) -- 6 equivalent calls inferred from this helper
	if lobbyLockerOwned and lobbyLockerOwned.Enabled ~= enabled then
		lobbyLockerOwned.Enabled = enabled
	end
end

local function clearLocker() -- 3 equivalent calls inferred from this helper
	lastModel = nil
	foundLockerPosition = nil
	if lobbyLockerOwned then
		lobbyLockerOwned.Adornee = nil
	end
	setEnabled(false) -- inferred equivalent call
end

local function getLockerPosition(model) -- 1 equivalent call inferred from this helper
	local success, pivot = pcall(model.GetPivot, model)
	if success and typeof(pivot) == "CFrame" then
		return pivot.Position
	end
	return nil
end

local function resolveLocker()
	local lobbyLockerIndex = LocalPlayer:GetAttribute("LobbyLockerIndex")
	if typeof(lobbyLockerIndex) ~= "number" then
		clearLocker() -- inferred equivalent call
		return
	end

	for _, model in ipairs(CollectionService:GetTagged("LobbyLocker")) do
		if model:IsA("Model") and model:GetAttribute("LobbyLockerIndex") == lobbyLockerIndex then
			local lockerPosition = getLockerPosition(model) -- inferred equivalent call
			if lockerPosition then
				local flag = lastModel ~= model
				lastModel = model
				foundLockerPosition = lockerPosition
				lobbyLockerOwned.Adornee = model
				if flag then
					setEnabled(false) -- inferred equivalent call
				end
				return
			end
		end
	end
	clearLocker() -- inferred equivalent call
end

local function updateDistanceVisibility()
	if not foundLockerPosition then
		setEnabled(false) -- inferred equivalent call
		return
	end

	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart or not humanoidRootPart:IsA("BasePart") then
		setEnabled(false) -- inferred equivalent call
		return
	end

	local offset = humanoidRootPart.Position - foundLockerPosition
	local dot = offset:Dot(offset)
	if lobbyLockerOwned.Enabled then
		if dot > 7744 then
			setEnabled(false) -- inferred equivalent call
		end
	elseif dot <= 6400 then
		setEnabled(true) -- inferred equivalent call
	end
end

function LobbyLockerHighlightController.Init(_)
	if debounce or not LobbyUIFlags.LobbyLockers then
		return
	end
	debounce = true

	lobbyLockerOwned = Instance.new("Highlight")
	lobbyLockerOwned.Name = "LobbyLockerOwned"
	lobbyLockerOwned.FillColor = color
	lobbyLockerOwned.FillTransparency = 0.5
	lobbyLockerOwned.OutlineColor = color2
	lobbyLockerOwned.OutlineTransparency = 0.05
	lobbyLockerOwned.DepthMode = Enum.HighlightDepthMode.Occluded
	lobbyLockerOwned.Adornee = nil
	lobbyLockerOwned.Enabled = false
	lobbyLockerOwned.Parent = workspace

	resolveLocker()
	lobbyLockerIndexChangedConnection = LocalPlayer:GetAttributeChangedSignal("LobbyLockerIndex"):Connect(resolveLocker)
	connection = CollectionService:GetInstanceAddedSignal("LobbyLocker"):Connect(resolveLocker)
	connection2 = CollectionService:GetInstanceRemovedSignal("LobbyLocker"):Connect(function(instance)
		if instance == lastModel then
			clearLocker() -- inferred equivalent call
		end
	end)

	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.2 then
			return
		end
		elapsed = 0
		updateDistanceVisibility()
	end)
end

function LobbyLockerHighlightController.Destroy()
	disconnect(renderSteppedConnection) -- inferred equivalent call
	disconnect(lobbyLockerIndexChangedConnection) -- inferred equivalent call
	disconnect(connection) -- inferred equivalent call
	disconnect(connection2) -- inferred equivalent call
	renderSteppedConnection = nil
	lobbyLockerIndexChangedConnection = nil
	connection = nil
	connection2 = nil
	if lobbyLockerOwned then
		lobbyLockerOwned:Destroy()
		lobbyLockerOwned = nil
	end
	lastModel = nil
	foundLockerPosition = nil
	elapsed = 0
	debounce = false
end

return LobbyLockerHighlightController