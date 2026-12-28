if workspace:WaitForChild("Values"):WaitForChild("IsLobby").Value then
	return nil
end

local isServer = game:GetService("RunService"):IsServer()
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local common = game.ReplicatedStorage.common
local redEvents = game.ReplicatedStorage.common.RedEvents

local ProximityPromptZS = require(common.ProximityPromptZS)
local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")
local Objective = require("@game/ReplicatedStorage/common/Objective")
local statusEffectLibrary = require(common.statusEffectLibrary)
local StatusCore = require(common.StatusCore)

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)
local MonetizationCatalog = require(ReplicatedStorage.common.ZS_Shared.Data.MonetizationCatalog)
local CurrencyFormat = require(ReplicatedStorage.common.ZS_Framework.UI.CurrencyFormat)
local PurchasePrompt = require(ReplicatedStorage.common.ZS_Shared.Util.PurchasePrompt)

local SkillTreeData
if isServer then
	SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
end

local DoReviveEvent = require(redEvents.Framework.DoReviveEvent)

local module

local v
local revivePrompts = {}
local dict = {}
local playerSet = {}
local objective
local byPlayer = {}
local reviveProductPrice

if isServer then
	Players.PlayerRemoving:Connect(function(player)
		byPlayer[player] = nil
	end)
end

local function getSelfRevives(player): number? -- 3 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return game.ServerScriptService.common.Data.Bindables.GetData:Invoke(player)
	end)
	if success and type(result) == "table" then
		return tonumber(result.SelfRevives) or 0
	end
	return nil
end

local function getReviveProductPrice()
	if reviveProductPrice then
		return reviveProductPrice
	end

	local priceInRobux = 35
	local product = MonetizationCatalog.GetProduct("Revive1")
	if product then
		local success, result = pcall(function()
			return MarketplaceService:GetProductInfo(product, Enum.InfoType.Product)
		end)
		if success and type(result) == "table" then
			priceInRobux = tonumber(result.PriceInRobux) or priceInRobux
		end
	end

	reviveProductPrice = priceInRobux
	return reviveProductPrice
end

local function updateDownedMarkers()
	if next(playerSet) then
		if not objective then
			objective = Objective.new({
				Type = "interact",
				Text = "Revive teammates",
				ImageID = statusEffectLibrary.Downed.Icon,
				AccentColor = Color3.fromRGB(255, 73, 73),
				IsPrimary = false,
				ProgressFormat = "",
			})
		end

		local markerParts = {}
		for k in playerSet do
			if k.Parent and k.Character and k.Character.PrimaryPart then
				table.insert(markerParts, k.Character.PrimaryPart)
			end
		end
		objective.MarkerParts = markerParts
	elseif objective then
		objective:Destroy()
		objective = nil
	end
end

if not isServer then
	DoReviveEvent:SetClientListener(function(list)
		local item = list[1]
		if item == "ChangeSelfPrompt" then
			local item2 = list[2]
			local item3 = tonumber(list[3])
			local item4 = list[4]
			local item5 = tonumber(list[5]) or 35
			if not ProximityPromptZS:GetPromptByIdentifier(item2) then
				while not ProximityPromptZS:GetPromptByIdentifier(item2) do
					task.wait()
				end
			end
			local prompt = ProximityPromptZS:GetPromptByIdentifier(item2)
			if item4 and item3 <= 0 then
				prompt.ObjectText = "Self Revive"
				prompt.ActionText = "Use AED+"
			elseif item4 then
				prompt.ActionText = "Use AED+"
				prompt.ObjectText = "(+1 AED) " .. item3 .. " Tokens"
			elseif item3 > 0 then
				prompt.ActionText = "Use Revive Token"
				prompt.ObjectText = item3 .. " Left"
			else
				prompt.ActionText = "Buy Revive Token"
				prompt.ObjectText = CurrencyFormat.Robux(item5)
			end
			prompt.HoldTime = 0.25
			prompt.ResetOnRelease = false
		elseif item == "BeingRevived" then
			local item2 = tonumber(list[2])
			local item3 = list[3]
			if v and not v.Inactive then
				v._PlayersReviving[item3] = item2
			end
		elseif item == "StoppedReviving" then
			local item2 = list[2]
			if v then
				v._PlayersReviving[item2] = nil
			end
		elseif item == "NotDowned" then
			local item2 = list[2]
			playerSet[item2] = nil
			updateDownedMarkers()
		end
	end)
else
	task.spawn(getReviveProductPrice)
	local progressionTracker = game:GetService("ServerStorage"):FindFirstChild("common")
		and game:GetService("ServerStorage").common:FindFirstChild("ProgressionTracker")
	if progressionTracker then
		module = require(progressionTracker)
	end
	local data = game.ServerScriptService.common:FindFirstChild("Data")
	if data then
		local bindables = data:FindFirstChild("Bindables")
		local boughtToken = bindables and bindables:FindFirstChild("BoughtToken")
		if boughtToken then
			boughtToken.Event:Connect(function(key, flag)
				if flag then
					local entry = dict[key]
					if entry then
						entry:RefreshSelfPrompt()
					end
					if revivePrompts[key] then
						revivePrompts[key][key].Triggered:Fire(key)
					end
				end
			end)
		end
	end
end

local Downed = {}
Downed.__index = Downed

function Downed.new(p)
	local self = setmetatable({}, Downed)
	if not isServer and p.Player == game.Players.LocalPlayer then
		v = self
	end
	self._PlayerState = require(common.PlayerHandler):WaitForPlayerState(p.Player)
	self._PlayersReviving = {}
	self._Player = p.Player
	self._UsedAED = false
	self._HasAED = false
	self.JoinConnection = nil
	self.EntitlementConnection = nil

	if isServer then
		local hasAED = byPlayer[self._Player]
		if hasAED ~= nil then
			self._HasAED = hasAED
		else
			task.defer(function()
				local hasAED = self._Player:GetAttribute("HasRevivePlusEntitlement") == true
				pcall(function()
					for _, gamePassId in ipairs(MonetizationCatalog.GetPassIds("RevivePlus")) do
						if MarketplaceService:UserOwnsGamePassAsync(self._Player.UserId, gamePassId) then
							hasAED = true
							return
						end
					end
				end)
				byPlayer[self._Player] = hasAED
				self._HasAED = hasAED
				self:RefreshSelfPrompt()
			end)
		end
		self.EntitlementConnection = self._Player:GetAttributeChangedSignal("HasRevivePlusEntitlement")
			:Connect(function()
				local hasRevivePlusEntitlement = self._Player:GetAttribute("HasRevivePlusEntitlement") == true
				byPlayer[self._Player] = hasRevivePlusEntitlement
				self._HasAED = hasRevivePlusEntitlement
				self:RefreshSelfPrompt()
			end)
	end
	self.ReviveProgress = 0
	self.Inactive = true
	if not isServer then
		self._StateConnections = {}
		local function stateChanged()
			if not self._PlayerState.IsDowned or self._PlayerState.IsDead then
				self:Deactivate()
			else
				self.Inactive = false
				self:RefreshMarkers()
			end
		end
		for _, propertyName in { "IsDowned", "IsDead" } do
			table.insert(
				self._StateConnections,
				self._PlayerState:GetPropertyChangedSignal(propertyName):Connect(stateChanged)
			)
		end
	end

	return self
end

function Downed:Serialize()
	return { self.Duration }
end

function Downed:CopyStatus(data, p)
	self._UsedAED = data._UsedAED

	self._RevivesLeft = data._RevivesLeft
	self.Duration = data.Duration
	self.ReviveProgress = data.ReviveProgress
	self.Inactive = data.Inactive
	if not self.Inactive then
		self:Apply(p, self.Duration)
	end
end

function Downed:DeletePrompts()
	if self._RevivePrompts then
		for _, revivePrompt in self._RevivePrompts do
			revivePrompt:Destroy()
		end
		revivePrompts[self._Player] = nil
		dict[self._Player] = nil
		self._RevivePrompts = nil
	end
	table.clear(self._PlayersReviving)
end

function Downed:RefreshMarkers()
	if isServer or self._Player == Players.LocalPlayer then
		return
	end
	if self._Player.Parent and self._PlayerState.IsDowned and not self._PlayerState.IsDead then
		playerSet[self._Player] = true
	else
		playerSet[self._Player] = nil
	end
	updateDownedMarkers()
end

function Downed:Deactivate()
	self.Inactive = true
	self.ReviveProgress = 0
	if self.JoinConnection then
		self.JoinConnection:Disconnect()
		self.JoinConnection = nil
	end
	self:DeletePrompts()
	if isServer then
		self._PlayerState.IsDowned = false
		self._PlayerState.BeingRevived = false
		local _ = self._PlayerState.HP > 0

		DoReviveEvent:FireAllClients({ "NotDowned", self._Player })
	else
		playerSet[self._Player] = nil
		updateDownedMarkers()
	end
end

function Downed:InitalizeRevives()
	if isServer then
		local playerDowns = GameState.Data.Variables.PlayerDowns or 3

		local extraDowns = SkillTreeData and SkillTreeData.getExtraDowns(self._Player) or 0
		self._RevivesLeft = playerDowns + extraDowns
	end
end

function Downed:ResetRunState()
	self:InitalizeRevives()
	self._UsedAED = false
end

function Downed:RefreshSelfPrompt()
	if not isServer then
		return
	end

	local reviveProductPrice = getReviveProductPrice()
	if self.Inactive then
		return
	end

	local revivePrompt = self._RevivePrompts and self._RevivePrompts[self._Player]
	if not revivePrompt or not revivePrompt.Enabled then
		return
	end

	local selfRevives = getSelfRevives(self._Player) -- inferred equivalent call
	if not selfRevives then
		return
	end
	local v = self._HasAED and not self._UsedAED
	DoReviveEvent:FireClient(self._Player, {
		"ChangeSelfPrompt",
		revivePrompt._Identifier,
		tostring(selfRevives),
		v or nil,
		tostring(reviveProductPrice),
	})
end

local function canRevive(player, player2)
	if player:GetAttribute("SwarmNoRevive") or player == player2 or not player.Parent or not player2.Parent then
		return false
	end
	local playerState = PlayerHandler:GetPlayerState(player)
	local humanoidRootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local humanoidRootPart2 = player2.Character and player2.Character:FindFirstChild("HumanoidRootPart")

	return playerState
		and not playerState.IsDead
		and not playerState.IsDowned
		and not playerState.InSwanSong
		and playerState.HP > 0
		and humanoidRootPart
		and humanoidRootPart2
		and (humanoidRootPart.Position - humanoidRootPart2.Position).Magnitude <= 12
end

function Downed:Apply(p, duration: number, flag: boolean?)
	self.Duration = duration or 30
	self.Inactive = false
	self._MaxReviveTime = 5

	if isServer and not self._RevivesLeft then
		self:InitalizeRevives()
	end

	if self.JoinConnection then
		self.JoinConnection:Disconnect()
		self.JoinConnection = nil
	end
	self:DeletePrompts()

	local player = p.Player

	local hasPrimaryPart = false
	if player.Character and player.Character.Parent then
		hasPrimaryPart = player.Character.PrimaryPart ~= nil
	end

	if hasPrimaryPart then
		if isServer then
			local primaryPart = player.Character.PrimaryPart
			if not primaryPart then
				return
			end

			if module and not flag then
				module:AddToLeaderStat(player, "Downs", 1)
			end

			table.clear(self._PlayersReviving)

			local function onInteractBegan(player2)
				if
					not self.Inactive
					and self._PlayerState.IsDowned
					and canRevive(player2, player)
					and player2 ~= player
					and not self._PlayersReviving[player2]
				then
					local v = if (module and module:GetClass(player2)) == "Medic" then 2.5 else 5
					local interactSpeedMult = SkillTreeData and SkillTreeData.getInteractSpeedMult(player2) or 1

					local clamped = math.max(0.1, v / interactSpeedMult - 0.33)
					self._PlayersReviving[player2] = clamped
					DoReviveEvent:FireClient(player, { "BeingRevived", tostring(clamped), player2 })
				end
			end
			local function onInteractEnded(key)
				if key ~= player and self._PlayersReviving[key] then
					self._PlayersReviving[key] = nil
					DoReviveEvent:FireClient(player, { "StoppedReviving", key })
				end
			end
			local function onTriggered(player2)
				if player2:GetAttribute("SwarmNoRevive") then return end
				if not self.Inactive and player2 == player then
					local v = self._HasAED and not self._UsedAED
					local selfRevives = getSelfRevives(player2) -- inferred equivalent call
					if not selfRevives and not v then
						for _ = 1, 3 do
							task.wait(0.25)
							selfRevives = getSelfRevives(player2) -- inferred equivalent call
							if selfRevives then
								break
							end
						end
						if not selfRevives or self.Inactive then
							return
						end
					end
					if v or (selfRevives or 0) > 0 then
						self._PlayersReviving[player2] = 5
						DoReviveEvent:FireClient(player, { "BeingRevived", tostring(5), player2 })

						self._RevivePrompts[player2].Enabled = false

						self._RevivesLeft += 1

						if v then
							self._UsedAED = true
						else
							local dataStore2 = require("@game/ServerStorage/common/DataStore2")(
								game.ServerScriptService.common.Data.MAIN_DATASTORE_NAME.Value,
								player
							)
							dataStore2:Update(function(p)
								if not p.SelfRevives then
									p.SelfRevives = 0
								end
								p.SelfRevives -= 1
								return p
							end)
						end

						local sound = Instance.new("Sound")
						sound.SoundId = "rbxassetid://9057348814"
						sound.Volume = 1

						local sound2 = Instance.new("Sound")
						sound2.SoundId = "rbxassetid://9057349072"
						sound2.Volume = 2

						sound.Parent = primaryPart
						sound2.Parent = primaryPart

						sound:Play()
						sound2:Play()

						task.delay(5, function()
							if not primaryPart.Parent then
								return
							end
							sound:Destroy()
							sound2:Destroy()
							local sound3 = Instance.new("Sound")
							sound3.SoundId = "rbxassetid://4879269872"
							sound3.Volume = 1
							sound3.Parent = primaryPart
							sound3:Play()
							task.wait(10)
							sound3:Destroy()
						end)
					else
						local product = MonetizationCatalog.GetProduct("Revive1")
						if product then
							PurchasePrompt.Product(player2, product)
						end
					end
				end
			end

			self._RevivePrompts = {}

			local function createPrompt(player2)
				local class = module and module:GetClass(player2)
				local proximityPromptZS = ProximityPromptZS.new({
					ActionText = "REVIVE",
					ObjectText = player.Name,
					Part = primaryPart,
					Range = 6,
					Obstructable = false,
					HoldTime = if class == "Medic" then 2.5 else 5,
					ResetOnRelease = true,
					Players = { player2 },
				})

				self._RevivePrompts[player2] = proximityPromptZS
				proximityPromptZS.InteractBegan:Connect(onInteractBegan)
				proximityPromptZS.InteractEnded:Connect(onInteractEnded)
				proximityPromptZS.Triggered:Connect(onTriggered)
			end

			for _, player2 in Players:GetPlayers() do
				createPrompt(player2)
			end

			self.JoinConnection = Players.PlayerAdded:Connect(createPrompt)

			revivePrompts[player] = self._RevivePrompts
			dict[player] = self

			task.spawn(self.RefreshSelfPrompt, self)
		elseif self._PlayerState.IsDowned and not self._PlayerState.IsDead then
			self:RefreshMarkers()
		else
			self:Deactivate()
		end
	end
end

function Downed:Update(fn)
	if self.Inactive then
		return
	end

	if isServer then
		for player in self._PlayersReviving do
			if not (player.Parent and (player == self._Player or canRevive(player, self._Player))) then
				self._PlayersReviving[player] = nil
				DoReviveEvent:FireClient(self._Player, { "StoppedReviving", player })
			end
		end

		self._PlayerState.BeingRevived = next(self._PlayersReviving) ~= nil
	end

	if not self._PlayerState.BeingRevived then
		self.Duration -= fn
	end

	if self.Duration <= 0 then
		self.Duration = 0
	end

	if isServer and (self._PlayerState.HP > 0 or self._PlayerState.IsDead) then
		self:Deactivate()
		return
	end

	if next(self._PlayersReviving) then
		local maxReviveTime = self._MaxReviveTime
		for k, maxReviveTime2 in self._PlayersReviving do
			if maxReviveTime2 > self._MaxReviveTime then
				self._MaxReviveTime = maxReviveTime2
			end
			self._PlayersReviving[k] -= fn
			if self._PlayersReviving[k] <= 0 then
				self._PlayersReviving[k] = 0
			end
			if maxReviveTime >= self._PlayersReviving[k] then
				maxReviveTime = self._PlayersReviving[k]
			end
		end
		self.ReviveProgress = math.clamp(1 - maxReviveTime / self._MaxReviveTime, 0, 1)
	else
		self.ReviveProgress = 0
	end

	if isServer and self.ReviveProgress >= 1 then
		local playerState = self._PlayerState
		local player = self._Player
		if player.Character then
			local forceField = Instance.new("ForceField")
			forceField.Parent = player.Character
			game:GetService("Debris"):AddItem(forceField, 5)
		end
		playerState.PreviousDamage = math.huge
		playerState.LastHit = math.max(playerState.LastHit, os.clock() + 5)

		for _, v in StatusCore.getByTag(playerState, StatusCore.Tags.Ailment) do
			StatusCore.remove(playerState, v.Name)
		end

		playerState.HP = 100
		self._RevivesLeft -= 1
		self:Deactivate()

		task.spawn(function()
			local success, result = pcall(function()
				local place = game:GetService("ServerStorage"):FindFirstChild("place")
				local storyModule = place and place:FindFirstChild("StoryModule")
				if not storyModule then
					return
				end
				for _, nPC in require(storyModule):GetAllNPCs() do
					local hrp = nPC.HRP

					if
						nPC.CanBeStunned ~= false
						and hrp
						and hrp.Parent
						and player:DistanceFromCharacter(hrp.Position) < 10
					then
						nPC:Stun(3, "Revive")
					end
				end
			end)
			if not success then
				warn("[Downed] Revive completed, but nearby NPC stun failed:", result)
			end
		end)
		return
	end

	if isServer and (self.Duration <= 0 or self._RevivesLeft <= 0) then
		if self._PlayerState.HP <= 0 then
			self._PlayerState.IsDead = true
		end
		self:Deactivate()
	end
end

function Downed:Destroy()
	if self._StateConnections then
		for _, stateConnection in self._StateConnections do
			stateConnection:Disconnect()
		end
	end
	if v == self then
		v = nil
	end
	if self.JoinConnection then
		self.JoinConnection:Disconnect()
		self.JoinConnection = nil
	end

	self:DeletePrompts()
	if self.EntitlementConnection then
		self.EntitlementConnection:Disconnect()
		self.EntitlementConnection = nil
	end
	playerSet[self._PlayerState.Player] = nil
	updateDownedMarkers()
	setmetatable(self, nil)
	table.clear(self)
	table.freeze(self)
end

return Downed