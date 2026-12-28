local Players = game:GetService("Players")

local common = game.ReplicatedStorage.common
local hpbar = script.hpbar
local Visibility = require(script.Visibility)

local images = {
	Assault = "rbxassetid://4458718282",
	Medic = "rbxassetid://2706886795",
	Sniper = "rbxassetid://4458692655",
	Support = "rbxassetid://2706886028",
	Arcade = "rbxassetid://112766246588072",
}

local colors = {
	Low = Color3.fromRGB(255, 148, 148),
	Medium = Color3.fromRGB(255, 249, 158),
	High = Color3.fromRGB(178, 255, 161),
}

local PlayerHandler = require(common.PlayerHandler)
local StatusEffect_Util = require(common.NPCs_Shared.Utils.StatusEffect_Util)

local currentHealth = 100
local byPlayer = {}
local currentPlayer

local HealthBarController = {}

local function createStatusFrame(parent)
	parent.ClipsDescendants = false

	local status = Instance.new("Frame")
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.Position = UDim2.fromScale(0, 1.05)
	status.Size = UDim2.fromScale(1, 0.45)

	local uiGridLayout = Instance.new("UIGridLayout")
	uiGridLayout.CellSize = UDim2.fromScale(0.11, 1)
	uiGridLayout.CellPadding = UDim2.fromScale(0.01, 0.2)
	uiGridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	uiGridLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	uiGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiGridLayout.Parent = status

	status.Parent = parent
	return status
end

local function addHealthBar(player, instance)
	local entry = byPlayer[player]
	if not entry or player == currentPlayer then
		return
	end

	instance = instance or player.Character
	local name = player.Name
	local loadingStatus = workspace:WaitForChild("LoadingStatus")

	local startTime = tick()
	while (not instance or instance.Parent == nil) and tick() - startTime < 30 do
		instance = player.Character
		if not instance then
			task.wait(0.5)
		end
	end

	if not instance or player.Character ~= instance then
		warn("HealthBarController: Character not found for player", name)
		return
	end

	if entry.currentCharacter ~= instance then
		return
	end

	local head = instance:WaitForChild("Head", 10)
	if not head or head.Parent ~= instance then
		warn("HealthBarController: Head not found for player", name)
		return
	end

	local value = "Assault"
	local text = 0

	local player2 = loadingStatus.Players:WaitForChild(name, 3)
	if player2 then
		local class = player2:WaitForChild("Class", 3)
		local level = player2:WaitForChild("Level", 3)
		if class then value = class.Value end
		if level then text = level.Value end
	end

	if byPlayer[player] ~= entry or player.Character ~= instance then
		return
	end
	if instance.Parent and head.Parent == instance then
		local hpbarClone = hpbar:Clone()
		Visibility.SetEnabled(hpbarClone, hpbarClone.Enabled)
		hpbarClone.Parent = head

		local image = images[value] or "rbxassetid://4458718282"
		hpbarClone.ImageLabel.Image = image

		hpbarClone.Username.Text = "@" .. player.Name
		hpbarClone.DisplayName.Text = player.DisplayName or player.Name
		hpbarClone.LevelLabel.Text = tostring(text)

		if player.MembershipType == Enum.MembershipType.Premium then
			hpbarClone.PremiumIcon.Visible = true
			hpbarClone.DisplayName.Position = UDim2.new(0.285, 0, 0.1, 0)
			hpbarClone.DisplayName.Size = UDim2.new(0.71, 0, 0.5, 0)
		end

		if text >= 100 then
			hpbarClone.LevelLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
			hpbarClone.ImageLabel.ImageColor3 = Color3.fromRGB(255, 215, 0)
		end

		local success, result = pcall(function()
			return PlayerHandler:WaitForPlayerState(player)
		end)

		if success and result then
			local healthChangedConnection = result.HealthChanged:Connect(function(health: number, _: number)
				if not hpbarClone or not hpbarClone.Parent then
					return
				end

				local maxHP = result.MaxHP or 100
				currentHealth = health

				local backgroundColor
				if health <= maxHP * 0.4 then
					backgroundColor = colors.Low
				elseif health <= maxHP * 0.6 then
					backgroundColor = colors.Medium
				else
					backgroundColor = colors.High
				end

				hpbarClone.Bar.HPFill.BackgroundColor3 = backgroundColor
				hpbarClone.Bar.HPFill.Size = UDim2.new(math.clamp(health / maxHP, 0, 1), 0, 1, 0)
			end)

			local connection
			if result.StatusContainer then
				connection = StatusEffect_Util.BindIconFrame(result.StatusContainer, createStatusFrame(hpbarClone))
			end

			instance.AncestryChanged:Connect(function()
				if not instance.Parent then
					healthChangedConnection:Disconnect()
					if connection then
						connection:Disconnect()
					end
				end
			end)
		else
			warn("HealthBarController: Failed to get player state for", name)
		end
	else
		warn("HealthBarController: Character or head no longer exists for", name)
	end
end

local function cleanupTrackedPlayer(player) -- 1 equivalent call inferred from this helper
	local entry = byPlayer[player]
	if not entry then
		return
	end

	if entry.characterAddedConn then
		entry.characterAddedConn:Disconnect()
	end

	byPlayer[player] = nil
end

local function trackPlayer(player)
	if not currentPlayer or player == currentPlayer or byPlayer[player] then
		return
	end

	local v = {}

	local function onCharacterAdded(character) -- 1 equivalent call inferred from this helper
		v.currentCharacter = character
		task.spawn(function()
			local humanoid = character:WaitForChild("Humanoid", 10)
			if humanoid then
				humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end)
		task.spawn(addHealthBar, player, character)
	end

	byPlayer[player] = v
	v.characterAddedConn = player.CharacterAdded:Connect(onCharacterAdded)

	if player.Character then
		onCharacterAdded(player.Character) -- inferred equivalent call
	end
end

function HealthBarController:Init(player)
	currentPlayer = player

	if not player.Character then
		player.CharacterAdded:Wait()
	end

	Players.PlayerAdded:Connect(trackPlayer)
	Players.PlayerRemoving:Connect(function(player)
		cleanupTrackedPlayer(player) -- inferred equivalent call
	end)

	for _, player2 in Players:GetPlayers() do
		task.defer(trackPlayer, player2)
	end
end

return HealthBarController