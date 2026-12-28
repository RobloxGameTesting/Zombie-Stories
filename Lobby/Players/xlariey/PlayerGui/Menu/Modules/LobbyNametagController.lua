local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local images = {
	Assault = "rbxassetid://4458718282",
	Medic = "rbxassetid://2706886795",
	Sniper = "rbxassetid://4458692655",
	Support = "rbxassetid://2706886028",
}

local LobbyNametagController = {}
LobbyNametagController.__index = LobbyNametagController

local function disconnectConnection(connection) -- 2 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

function LobbyNametagController.new(usePerfCulling)
	local self = setmetatable({}, LobbyNametagController)
	self.LocalPlayer = Players.LocalPlayer
	self.MetaFolder = nil
	self.PlayerEntries = {}
	self.GlobalConnections = {}

	self.UsePerfCulling = usePerfCulling or false
	self.VisAccumulator = 0
	self.Suppressed = false
	return self
end

function LobbyNametagController:_createBillboard(_, character)
	local head = character:FindFirstChild("Head") or character:WaitForChild("Head", 10)
	if not head then
		return nil
	end

	local common = ReplicatedStorage:FindFirstChild("common")
	local ZS_Framework = common and common:FindFirstChild("ZS_Framework")
	local modules = ZS_Framework and ZS_Framework:FindFirstChild("Modules")
	local controllers = modules and modules:FindFirstChild("Controllers")
	local healthBarController = controllers and controllers:FindFirstChild("HealthBarController")
	local hpbar = healthBarController and healthBarController:FindFirstChild("hpbar")
	if not hpbar or not hpbar:IsA("BillboardGui") then
		warn("[LobbyNametagController] Premade HealthBarController.hpbar was not found.")
		return nil
	end

	local lobbyNametag = head:FindFirstChild("LobbyNametag")
	if lobbyNametag then
		lobbyNametag:Destroy()
	end

	local hpbarLobbyNametag = hpbar:Clone()
	hpbarLobbyNametag.Name = "LobbyNametag"
	hpbarLobbyNametag.Adornee = head
	hpbarLobbyNametag.Parent = head
	return hpbarLobbyNametag
end

function LobbyNametagController:_applyMetaToTag(player)
	local playerEntry = self.PlayerEntries[player]
	if not playerEntry or not playerEntry.Tag then
		return
	end

	local child = self.MetaFolder and self.MetaFolder:FindFirstChild(player.Name)
	if not child then
		playerEntry.Tag.Enabled = false
		return
	end

	local class = child:FindFirstChild("Class")
	local level = child:FindFirstChild("Level")
	local hideLevel = child:FindFirstChild("HideLevel")
	local value = class and class.Value or "Assault"
	local value2 = level and level.Value or 0
	local value3 = hideLevel and hideLevel.Value == true

	local imageLabel = playerEntry.Tag:FindFirstChild("ImageLabel")
	if imageLabel and imageLabel:IsA("ImageLabel") then
		imageLabel.Image = images[value] or "rbxassetid://4458718282"
	end

	local levelLabel = playerEntry.Tag:FindFirstChild("LevelLabel")
	if levelLabel and levelLabel:IsA("TextLabel") then
		levelLabel.Text = value3 and "—" or tostring(value2)
		if not value3 and value2 >= 100 then
			levelLabel.TextColor3 = Color3.fromRGB(255, 219, 94)
		else
			levelLabel.TextColor3 = Color3.fromRGB(123, 214, 255)
		end
	end

	local displayName = playerEntry.Tag:FindFirstChild("DisplayName")
	if displayName and displayName:IsA("TextLabel") then
		displayName.Text = player.DisplayName
	end

	local username = playerEntry.Tag:FindFirstChild("Username")
	if username and username:IsA("TextLabel") then
		username.Text = "@" .. player.Name
	end

	playerEntry.Tag.Enabled = not self.Suppressed
end

function LobbyNametagController:_attachTag(player, character)
	if player == self.LocalPlayer then
		return
	end

	local playerEntry = self.PlayerEntries[player]
	if not playerEntry then
		playerEntry = { Connections = {}, Tag = nil }
		self.PlayerEntries[player] = playerEntry
	end

	if playerEntry.Tag then
		playerEntry.Tag:Destroy()
		playerEntry.Tag = nil
	end

	task.spawn(function()
		local billboard = self:_createBillboard(player, character)
		if self.PlayerEntries[player] ~= playerEntry or player.Character ~= character or not character.Parent then
			if billboard then
				billboard:Destroy()
			end
			return
		end
		if not billboard then
			return
		end

		playerEntry.Tag = billboard
		self:_applyMetaToTag(player)
	end)
end

function LobbyNametagController:_detachPlayer(key)
	local playerEntry = self.PlayerEntries[key]
	if not playerEntry then
		return
	end

	for _, connection in ipairs(playerEntry.Connections) do
		disconnectConnection(connection) -- inferred equivalent call
	end

	if playerEntry.Tag then
		playerEntry.Tag:Destroy()
	end

	self.PlayerEntries[key] = nil
end

function LobbyNametagController:_trackPlayer(player)
	if player == self.LocalPlayer then
		return
	end

	self:_detachPlayer(player)
	local playerEntry = { Connections = {}, Tag = nil }
	self.PlayerEntries[player] = playerEntry

	table.insert(playerEntry.Connections, player.CharacterAdded:Connect(function(character)
		self:_attachTag(player, character)
	end))

	table.insert(playerEntry.Connections, player.CharacterAppearanceLoaded:Connect(function(character)
		self:_attachTag(player, character)
	end))

	if player.Character then
		self:_attachTag(player, player.Character)
	end

	if self.MetaFolder then
		local child = self.MetaFolder:FindFirstChild(player.Name)
		if child then
			local function bindMetaValue(valueBase)
				if valueBase.Name ~= "Class" and valueBase.Name ~= "Level" and valueBase.Name ~= "HideLevel" then
					return
				end
				if not valueBase:IsA("ValueBase") then
					return
				end
				table.insert(playerEntry.Connections, valueBase.Changed:Connect(function()
					self:_applyMetaToTag(player)
				end))
			end

			for _, child2 in ipairs(child:GetChildren()) do
				bindMetaValue(child2)
			end

			table.insert(playerEntry.Connections, child.ChildAdded:Connect(function(child)
				bindMetaValue(child)
				self:_applyMetaToTag(player)
			end))

			table.insert(playerEntry.Connections, child.ChildRemoved:Connect(function()
				self:_applyMetaToTag(player)
			end))
		end
	end
end

function LobbyNametagController:_updateDistanceVisibility()
	if self.Suppressed then
		return
	end

	local character = self.LocalPlayer and self.LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return
	end

	local currentCamera = self.UsePerfCulling and workspace.CurrentCamera or nil

	for k, playerEntry in pairs(self.PlayerEntries) do
		if playerEntry.Tag and playerEntry.Tag.Parent then
			local hasChild = self.MetaFolder and self.MetaFolder:FindFirstChild(k.Name) ~= nil
			local character2 = k.Character
			local head = character2 and character2:FindFirstChild("Head")
			if head and hasChild then
				local distance = (head.Position - humanoidRootPart.Position).Magnitude
				if self.UsePerfCulling and currentCamera then
					local offset = head.Position - currentCamera.CFrame.Position
					if offset.Magnitude > 0 and offset.Unit:Dot(currentCamera.CFrame.LookVector) < -0.2 then
						playerEntry.Tag.Enabled = false
						continue
					end
				end
				playerEntry.Tag.Enabled = distance <= 120
			else
				playerEntry.Tag.Enabled = false
			end
		end
	end
end

function LobbyNametagController:SetSuppressed(suppressed)
	self.Suppressed = suppressed == true
	for _, playerEntry in pairs(self.PlayerEntries) do
		if playerEntry.Tag and playerEntry.Tag.Parent then
			playerEntry.Tag.Enabled = not self.Suppressed
		end
	end
end

function LobbyNametagController:Init()
	self.MetaFolder = workspace:FindFirstChild("LobbyPlayerMeta") or workspace:WaitForChild("LobbyPlayerMeta", 30)
	if not self.MetaFolder then
		warn("[LobbyNametagController] LobbyPlayerMeta folder was not found.")
		return
	end

	for _, player in ipairs(Players:GetPlayers()) do
		self:_trackPlayer(player)
	end

	table.insert(self.GlobalConnections, Players.PlayerAdded:Connect(function(player)
		self:_trackPlayer(player)
	end))

	table.insert(self.GlobalConnections, Players.PlayerRemoving:Connect(function(player)
		self:_detachPlayer(player)
	end))

	table.insert(self.GlobalConnections, self.MetaFolder.ChildAdded:Connect(function(child)
		local player = Players:FindFirstChild(child.Name)
		if player and self.PlayerEntries[player] then
			self:_trackPlayer(player)
		end
	end))

	table.insert(self.GlobalConnections, RunService.RenderStepped:Connect(function(dt)
		if self.UsePerfCulling then
			self.VisAccumulator += dt
			if self.VisAccumulator < 0.125 then
				return
			end
			self.VisAccumulator = 0
		end
		self:_updateDistanceVisibility()
	end))
end

function LobbyNametagController:Destroy()
	for k in pairs(self.PlayerEntries) do
		self:_detachPlayer(k)
	end

	for _, globalConnection in ipairs(self.GlobalConnections) do
		disconnectConnection(globalConnection) -- inferred equivalent call
	end

	table.clear(self.GlobalConnections)
end

return LobbyNametagController