local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

local LobbyPlayerHoverController = {}

local debounce = false
local options
local lobbyProfileHover
local promptBillboard
local prompt
local uiStroke
local renderSteppedConnection
local inputBeganConnection
local characterAddedConnection
local raycastParams
local elapsed = 0
local lastPlayer
local userId = 0
local lastTime = 0

local function disconnect(connection) -- 3 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function canInspect() -- 1 equivalent call inferred from this helper
	return options and (not options.CanInspect or options.CanInspect())
end

local function clearHighlight() -- 1 equivalent call inferred from this helper
	if
		not lastPlayer
		and lobbyProfileHover
		and not lobbyProfileHover.Enabled
		and promptBillboard
		and not promptBillboard.Enabled
	then
		return
	end
	lastPlayer = nil
	if lobbyProfileHover then
		lobbyProfileHover.Enabled = false
	end
	if promptBillboard then
		promptBillboard.Enabled = false
	end
end

local function updateRaycastFilter() -- 1 equivalent call inferred from this helper
	if not raycastParams then
		return
	end
	local filterDescendantsInstances = {}
	if LocalPlayer.Character then
		table.insert(filterDescendantsInstances, LocalPlayer.Character)
	end
	local ignore = workspace:FindFirstChild("Ignore")
	if ignore then
		table.insert(filterDescendantsInstances, ignore)
	end
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
end

local function playerFromResult(raycastResult): Player?
	local instance = raycastResult and raycastResult.Instance
	if not instance then
		return nil
	end
	local model = instance
	while model and model ~= workspace do
		if model:IsA("Model") then
			local player = Players:GetPlayerFromCharacter(model)
			if player and player ~= LocalPlayer then
				return player
			end
		end
		model = model.Parent
	end
	return nil
end

local function inspectOrigin(currentCamera) -- 1 equivalent call inferred from this helper
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	return humanoidRootPart and humanoidRootPart.Position or currentCamera.CFrame.Position
end

local function raycastAt(origin)
	if not canInspect() then -- inferred equivalent call
		return nil
	end
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return nil
	end
	local vector = origin or UserInputService:GetMouseLocation()
	local ray = currentCamera:ViewportPointToRay(vector.X, vector.Y)
	local raycastResult = workspace:Raycast(ray.Origin, ray.Direction * 600, raycastParams)
	if not raycastResult then
		return nil
	end
	if (raycastResult.Position - inspectOrigin(currentCamera)).Magnitude > 30 then -- inferred equivalent call
		return nil
	end
	return playerFromResult(raycastResult)
end

local function raycastInput(input)
	local guiInset = GuiService:GetGuiInset()
	local vector2 = Vector2.new(input.Position.X, input.Position.Y)
	local list = {
		vector2,
		UserInputService:GetMouseLocation(),
		vector2 + guiInset,
		vector2 - guiInset,
	}
	local v
	for _, item in ipairs(list) do
		local result = raycastAt(item)
		if result == lastPlayer then
			return result
		end
		v = v or result
	end
	return v
end

local function showHighlight(player)
	if not player or not player.Character then
		clearHighlight() -- inferred equivalent call
		return
	end
	local upperTorso = player.Character:FindFirstChild("UpperTorso")
		or player.Character:FindFirstChild("Torso")
		or player.Character:FindFirstChild("HumanoidRootPart")
	if
		player == lastPlayer
		and lobbyProfileHover.Adornee == player.Character
		and promptBillboard.Adornee == upperTorso
	then
		return
	end
	lastPlayer = player
	if lobbyProfileHover.Adornee ~= player.Character then
		lobbyProfileHover.Adornee = player.Character
	end
	lobbyProfileHover.Enabled = true
	if promptBillboard.Adornee ~= upperTorso then
		promptBillboard.Adornee = upperTorso
	end
	promptBillboard.Enabled = promptBillboard.Adornee ~= nil
end

local function updateHover() -- 1 equivalent call inferred from this helper
	local player = raycastAt()
	showHighlight(player)
end

local function createPromptBillboard()
	local lobbyProfileHoverPrompt = Instance.new("BillboardGui")
	lobbyProfileHoverPrompt.Name = "LobbyProfileHoverPrompt"
	lobbyProfileHoverPrompt.AlwaysOnTop = true
	lobbyProfileHoverPrompt.Enabled = false
	lobbyProfileHoverPrompt.LightInfluence = 0
	lobbyProfileHoverPrompt.MaxDistance = 600
	lobbyProfileHoverPrompt.Size = UDim2.fromOffset(210, 24)
	lobbyProfileHoverPrompt.StudsOffsetWorldSpace = Vector3.new(0, 0.2, 0)
	lobbyProfileHoverPrompt.Parent = LocalPlayer:WaitForChild("PlayerGui")

	prompt = Instance.new("TextLabel")
	prompt.Name = "Prompt"
	prompt.Size = UDim2.fromScale(1, 1)
	prompt.BackgroundTransparency = 1
	prompt.Font = Enum.Font.GothamBold
	prompt.Text = UserInputService.TouchEnabled and not UserInputService.MouseEnabled and "DOUBLE TAP TO VIEW PROFILE"
		or "DOUBLE CLICK TO VIEW PROFILE"

	prompt.TextColor3 = Color3.fromRGB(255, 255, 255)
	prompt.TextSize = 11
	prompt.TextTruncate = Enum.TextTruncate.AtEnd
	prompt.Parent = lobbyProfileHoverPrompt

	uiStroke = Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	uiStroke.Color = Color3.fromRGB(3, 8, 13)
	uiStroke.Thickness = 1.5
	uiStroke.Transparency = 0.08
	uiStroke.Parent = prompt

	return lobbyProfileHoverPrompt
end

function LobbyPlayerHoverController.Init(options2)
	if debounce then
		return
	end
	debounce = true
	options = options2 or {}
	raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	updateRaycastFilter() -- inferred equivalent call
	characterAddedConnection = LocalPlayer.CharacterAdded:Connect(function()
		task.defer(updateRaycastFilter)
	end)

	lobbyProfileHover = Instance.new("Highlight")
	lobbyProfileHover.Name = "LobbyProfileHover"
	lobbyProfileHover.FillColor = Color3.fromRGB(255, 184, 84)
	lobbyProfileHover.FillTransparency = 1
	lobbyProfileHover.OutlineColor = Color3.fromRGB(255, 230, 156)
	lobbyProfileHover.OutlineTransparency = 0.08
	lobbyProfileHover.DepthMode = Enum.HighlightDepthMode.Occluded
	lobbyProfileHover.Enabled = false
	lobbyProfileHover.Parent = workspace
	promptBillboard = createPromptBillboard()

	task.defer(function()
		RunService.RenderStepped:Wait()
		if not lobbyProfileHover or not promptBillboard or lastPlayer then
			return
		end
		lobbyProfileHover.OutlineTransparency = 1
		prompt.TextTransparency = 1
		uiStroke.Transparency = 1
		for _, player in ipairs(Players:GetPlayers()) do
			if lastPlayer or not lobbyProfileHover then
				break
			end
			local character = player.Character

			local upperTorso = character
				and (
					character:FindFirstChild("UpperTorso")
					or character:FindFirstChild("Torso")
					or character:FindFirstChild("HumanoidRootPart")
				)

			if not character or not upperTorso then
				continue
			end
			lobbyProfileHover.Adornee = character
			lobbyProfileHover.Enabled = true
			promptBillboard.Adornee = upperTorso
			promptBillboard.Enabled = true
			RunService.RenderStepped:Wait()
		end

		if lobbyProfileHover then
			lobbyProfileHover.OutlineTransparency = 0.08
			prompt.TextTransparency = 0
			uiStroke.Transparency = 0.08
			if lastPlayer and lastPlayer.Character then
				showHighlight(lastPlayer)
			else
				lobbyProfileHover.Enabled = false
				promptBillboard.Enabled = false
			end
		end
	end)

	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.1 then
			return
		end
		elapsed = 0
		updateHover() -- inferred equivalent call
	end)

	inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local player = raycastInput(input)
		if gameProcessed and player ~= lastPlayer then
			return
		end
		if not player then
			userId = 0
			return
		end
		showHighlight(player)

		local now = os.clock()
		if player.UserId == userId and now - lastTime <= 0.7 then
			userId = 0
			lastTime = 0
			if options.OpenProfile then
				options.OpenProfile(player.UserId)
			end
		else
			userId = player.UserId
			lastTime = now
		end
	end)
end

function LobbyPlayerHoverController.Destroy()
	disconnect(renderSteppedConnection) -- inferred equivalent call
	disconnect(inputBeganConnection) -- inferred equivalent call
	disconnect(characterAddedConnection) -- inferred equivalent call
	renderSteppedConnection = nil
	inputBeganConnection = nil
	characterAddedConnection = nil
	raycastParams = nil
	if lobbyProfileHover then
		lobbyProfileHover:Destroy()
		lobbyProfileHover = nil
	end
	if promptBillboard then
		promptBillboard:Destroy()
		promptBillboard = nil
	end
	prompt = nil
	uiStroke = nil
	debounce = false
end

return LobbyPlayerHoverController