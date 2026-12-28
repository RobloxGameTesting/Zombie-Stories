local common = game.ReplicatedStorage.common

local LocalPlayerController = require("./LocalPlayerController")
local PlayerHandler = require(common.PlayerHandler)

local byPlayer = {}
local instances = {}
local partsByPlayer = {}
local instances2 = {}
local connections = {}
local LocalPlayer = game.Players.LocalPlayer

local FlashlightController = {}

local function createFlashlightConstraints(player)
	local part = partsByPlayer[player]
	local instance = instances2[player]
	if instance then
		for _, instance2 in instance do
			instance2:Destroy()
		end
		instances2[player] = nil
	end
	if
		part
		and player.Character
		and player.Character:FindFirstChild("HumanoidRootPart")
		and player.Character:FindFirstChild("Head")
	then
		local humanoidRootPart = player.Character.HumanoidRootPart
		local head = player.Character.Head

		part.Anchored = false

		local attachment = Instance.new("Attachment")
		attachment.Parent = part
		local flashlightHeadAttachment = Instance.new("Attachment")
		flashlightHeadAttachment.Parent = head
		flashlightHeadAttachment.Name = "FlashlightHeadAttachment"
		local flashlightHRPAttachment = Instance.new("Attachment")
		flashlightHRPAttachment.Parent = humanoidRootPart
		flashlightHRPAttachment.Name = "FlashlightHRPAttachment"

		local alignPosition = Instance.new("AlignPosition")
		alignPosition.Attachment0 = attachment
		alignPosition.Attachment1 = flashlightHeadAttachment
		alignPosition.Responsiveness = 200
		alignPosition.MaxForce = math.huge
		alignPosition.Parent = part

		local alignOrientation = Instance.new("AlignOrientation")
		alignOrientation.Attachment0 = attachment
		alignOrientation.Attachment1 = flashlightHRPAttachment
		alignOrientation.Responsiveness = 100
		alignOrientation.Parent = part

		local v = {
			FlashlightAttachment = attachment,
			HeadAttachment = flashlightHeadAttachment,
			HRPAttachment = flashlightHRPAttachment,
			AlignPosition = alignPosition,
			AlignOrientation = alignOrientation,
		}

		instances2[player] = v
	end
end

local function createFlashlight(player, enabled: boolean)
	local instance = instances[player]
	assert(instance ~= nil, ("Player '%s' has no flashlight folder"):format(player.Name))

	local part = Instance.new("Part")
	part.Name = player.Name .. "Flashlight"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Massless = true

	for _, light in instance:GetDescendants() do
		if light:IsA("Light") then
			local lightClone = light:Clone()
			lightClone.Enabled = enabled
			lightClone.Parent = part
		end
	end

	partsByPlayer[player] = part
	part.Parent = workspace:FindFirstChild("Ignore") or workspace

	if player ~= LocalPlayer then
		createFlashlightConstraints(player)
	end

	part.Destroying:Connect(function()
		if partsByPlayer[player] == part then
			partsByPlayer[player] = nil
		end
	end)

	return part
end

local function removeFlashlight(player) -- 2 equivalent calls inferred from this helper
	local part = partsByPlayer[player]
	local instance = instances2[player]
	if part then
		part:Destroy()
		partsByPlayer[player] = nil
	end
	if instance then
		instances2[player] = nil
		for _, instance2 in instance do
			instance2:Destroy()
		end
	end
end

local function updateEnabled(player)
	local enabled = player:GetAttribute("FlashlightEnabled") == true and not byPlayer[player]
	local part = partsByPlayer[player]
	if enabled and not part and instances[player] then
		createFlashlight(player, true)
		return
	end
	if part then
		for _, light in part:GetChildren() do
			if light:IsA("Light") then
				light.Enabled = enabled
			end
		end
	end
end

local function setFolder(player, instance) -- 1 equivalent call inferred from this helper
	if instances[player] ~= instance then
		removeFlashlight(player) -- inferred equivalent call
		local connection = connections[player]
		if connection then
			connection:Disconnect()
		end
		instances[player] = instance
		connections[player] = if instance
			then instance.DescendantAdded:Connect(function(light)
				if light:IsA("Light") and instances[player] == instance then
					removeFlashlight(player) -- inferred equivalent call
					updateEnabled(player)
				end
			end)
			else nil
	end

	updateEnabled(player)
end

function FlashlightController:UpdatePlayerLookDirection(vector3: Vector3?, player)
	local part = partsByPlayer[player]
	if part then
		if player ~= LocalPlayer then
			if part then
				local instance = instances2[player]
				if instance and instance.HRPAttachment.Parent then
					local parent = instance.HRPAttachment.Parent
					instance.HRPAttachment.CFrame = parent.CFrame.Rotation:ToObjectSpace(CFrame.new(Vector3.zero, vector3))
				end
			end
		elseif LocalPlayerController.ThirdPerson and LocalPlayer.character then
			part.CFrame = workspace.CurrentCamera.CFrame.Rotation + LocalPlayerController.head.Position
		else
			part.CFrame = workspace.CurrentCamera.CFrame
		end
	end
end

local function setupPlayer(player)
	local function watchFolder(objectValue)
		if objectValue.Name ~= "FlashlightFolder" or not objectValue:IsA("ObjectValue") then
			return
		end
		local function updateFolder() -- 1 equivalent call inferred from this helper
			setFolder(player, objectValue.Value)
		end
		objectValue:GetPropertyChangedSignal("Value"):Connect(updateFolder)
		updateFolder() -- inferred equivalent call
	end

	player.ChildAdded:Connect(watchFolder)
	local flashlightFolder = player:FindFirstChild("FlashlightFolder")
	if flashlightFolder then
		watchFolder(flashlightFolder)
	end
	player:GetAttributeChangedSignal("FlashlightEnabled"):Connect(function()
		updateEnabled(player)
	end)
	updateEnabled(player)

	player.CharacterAdded:Connect(function(character)
		if player ~= LocalPlayer and partsByPlayer[player] then
			character:WaitForChild("HumanoidRootPart")
			character:WaitForChild("Head")
			if player.Character == character then
				createFlashlightConstraints(player)
			end
		end
	end)

	task.spawn(function()
		local instance = PlayerHandler:WaitForPlayerState(player)
		if instance then
			local function updateLifeState(isDead: boolean) -- 1 equivalent call inferred from this helper
				byPlayer[player] = isDead
				updateEnabled(player)
			end
			instance:GetPropertyChangedSignal("IsDead"):Connect(updateLifeState)
			updateLifeState(instance.IsDead) -- inferred equivalent call
		end
	end)
end

game.Players.PlayerAdded:Connect(setupPlayer)
game.Players.PlayerRemoving:Connect(function(player)
	setFolder(player) -- inferred equivalent call
	byPlayer[player] = nil
end)
for _, player in game.Players:GetPlayers() do
	setupPlayer(player)
end

return FlashlightController