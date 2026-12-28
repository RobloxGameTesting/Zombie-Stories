local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local npcs_Shared = game.ReplicatedStorage.common:WaitForChild("NPCs_Shared")
local Signal = require("@game/ReplicatedStorage/common/Signal")
local UIDManager = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/UIDManager")

local NPCRegistry = require("@game/ReplicatedStorage/common/NPCRegistry")

local DamageHelper_Util = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/DamageHelper_Util")
local Hitreg_Util = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/Hitreg_Util")
local isServer = game:GetService("RunService"):IsServer()
local CompatEvent = require("@game/ReplicatedStorage/common/RedEvents/NPC/CompatEvent")
local WepHandler
local ItemData = require(game.ReplicatedStorage.common:WaitForChild("ItemData"))

local StatusEffect_Util = require(npcs_Shared.Utils.StatusEffect_Util)
local StatusCore = require(game.ReplicatedStorage.common.StatusCore)

local dict = {}

local udim = UDim2.fromScale(6, 1)

local function createStatusBillboard(model, p)
	local head = model:FindFirstChild("Head", true)
	local adornee
	if head and head:IsA("BasePart") then
		adornee = head
	else
		adornee = model.PrimaryPart
			or model:FindFirstChild("HumanoidRootPart")
			or model:FindFirstChildWhichIsA("BasePart", true)
	end
	if not adornee then
		return
	end

	local compatStatus = Instance.new("BillboardGui")
	compatStatus.Name = "CompatStatus"
	compatStatus.Size = udim
	compatStatus.LightInfluence = 0
	compatStatus.MaxDistance = 120
	compatStatus.ResetOnSpawn = false
	compatStatus.Adornee = adornee

	local y = if adornee == head then 2.5 else model:GetExtentsSize().Y / 2 + 2.5
	compatStatus.StudsOffsetWorldSpace = Vector3.new(0, y, 0)

	local status = Instance.new("Frame")
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.Size = UDim2.fromScale(1, 1)
	status.Parent = compatStatus

	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0.02, 0)
	uiListLayout.Parent = status

	compatStatus.Parent = adornee
	StatusEffect_Util.BindIconFrame(p, status)
end

local function predictDamageNumber(p, value: number?)
	local instance = p.raycastResult and p.raycastResult.Instance
	if not instance then
		return
	end
	local DamageIndicator_Util = require(npcs_Shared.Utils.DamageIndicator_Util)
	DamageIndicator_Util.Init()
	DamageIndicator_Util.Predict(instance, value or 0)
end

local CompatibilityPatcher = {}
CompatibilityPatcher.AddedNPC = Signal.new()
CompatibilityPatcher.MirrorEvent = CompatEvent

function CompatibilityPatcher:Create(model, name: string, hp: number, uid: number?, maxHP: number?)
	local v = {}
	v.DontKill = false
	v.IsCompat = true
	v.Died = Signal.new()
	v.UID = isServer and UIDManager:GetUID() or uid
	v.Name = name
	v.Model = model
	v.MaxHP = maxHP or hp
	v.HP = hp
	v.PlayerHurtNPC = Signal.new()
	v.Destroyed = Signal.new()
	v.HealthChanged = Signal.new()
	v.MovementStateChanged = Signal.new()
	v.StatusUpdated = Signal.new()

	local containerFor = StatusCore.containerFor(v)
	if containerFor then
		v.CurrentEffects = containerFor:GetEffectMap()
		containerFor.Changed:Connect(function(p, _, p2)
			if v then
				v.StatusUpdated:Fire(p, p2)
			end
		end)
	end

	v.ApplyEffect = StatusEffect_Util.ApplyEffect
	v.RemoveEffect = StatusEffect_Util.RemoveEffect

	function v:SetKillable(isKillable: boolean)
		self.DontKill = if not isKillable then true else nil
		if isServer then
			CompatEvent:FireAllClients({
				Type = "Killable",
				UID = v.UID,
				isKillable = isKillable,
			})
		end
	end

	if isServer then
		v.UIDTable = DamageHelper_Util:GenUIDTable(model)
		model:AddTag("PatchNPC")
		model:SetAttribute("PatchUID", v.UID)
		model:SetAttribute("NPCName", name)

		model.ChildAdded:Connect(function(forceField)
			if not v then return end
			if forceField:IsA("ForceField") then
				v.Immune = true
				local destroyingConnection
				destroyingConnection = forceField.Destroying:Once(function()
					if not v then return end
					v.Immune = nil
					destroyingConnection = nil
				end)

				forceField.AncestryChanged:Connect(function(p, parent)
					if not v then return end
					if p == forceField and parent ~= model then
						v.Immune = nil
						if destroyingConnection then
							destroyingConnection:Disconnect()
							destroyingConnection = nil
						end
					end
				end)
			end
		end)

		model.AncestryChanged:Connect(function(_, parent)
			if parent == nil then
				dict[v] = nil
				StatusCore.destroyContainer(v)
				v.Destroyed:Fire()
				v.Died:Fire()
				v = nil
			end
		end)

		local v2 = {
			Type = "Add",
			Name = name,
			HP = hp,
			UID = v.UID,
		}
		CompatEvent:FireAllClients(v2)
		dict[v] = v2
		CompatibilityPatcher.AddedNPC:Fire(v)

		function v:DealDamage(player, amount: number, wepID: string?)
			local items = if player then { { Player = player, WepID = wepID, Fraction = 1 } } else {}
			self:DealSplitDamage(amount, items, player)
		end

		function v:DealSplitDamage(p: number, items, player)
			if self._Destroyed or self.IsDead or self.Immune then return end
			local hp = self.HP
			self:ChangeHealth(-p)
			local clamped = math.max(0, hp - self.HP)

			for _, item in items do
				if not WepHandler then
					WepHandler = require("@game/ServerStorage/common/WepHandler")
				end
				WepHandler:CreditDamage(item.Player, self, clamped * item.Fraction, item.WepID)
			end

			v.PlayerHurtNPC:Fire(self.HP, clamped, hp, player, {})

			if self.HP <= 0 then
				self:Kill(player)
			end
		end
	else
		NPCRegistry:AddNPC(v)

		local v2 = v
		local done = false
		local nPCRemovedConnection
		local function retire() -- 3 equivalent calls inferred from this helper
			if done then return end
			done = true
			if nPCRemovedConnection then
				nPCRemovedConnection:Disconnect()
			end
			v2.IsDead = true
			dict[v2] = nil
			StatusCore.destroyContainer(v2)
			v2.Destroyed:Fire()
			v2.Died:Fire()
		end
		nPCRemovedConnection = NPCRegistry.NPCRemoved:Connect(function(p)
			if p == v2 then
				retire() -- inferred equivalent call
			end
		end)
		local function checkModel(model): boolean
			if model:GetAttribute("PatchUID") == v.UID then
				v.Model = model

				v.UIDTable = DamageHelper_Util:GenUIDTable(model)
				if containerFor then
					local success, result = pcall(createStatusBillboard, model, containerFor)
					if not success then
						warn("[CompatibilityPatcher] Status billboard failed: " .. tostring(result))
					end
				end
				model.DescendantAdded:Connect(function(part)
					if part:IsA("BasePart") and part:GetAttribute("uid") then
						v.UIDTable[part:GetAttribute("uid")] = part
					end
				end)

				model.ChildAdded:Connect(function(forceField)
					if forceField:IsA("ForceField") then
						v.Immune = true
						local destroyingConnection
						destroyingConnection = forceField.Destroying:Once(function()
							CompatEvent.Immune = nil
							destroyingConnection = nil
						end)

						forceField.AncestryChanged:Connect(function(p, parent)
							if p == forceField and parent ~= model then
								v.Immune = nil
								if destroyingConnection then
									destroyingConnection:Disconnect()
									destroyingConnection = nil
								end
							end
						end)
					end
				end)

				model.AncestryChanged:Connect(function(_, parent)
					if parent == nil then
						retire() -- inferred equivalent call
						v = nil
					end
				end)
				CompatibilityPatcher.AddedNPC:Fire(v)
				return true
			end
			return false
		end
		local found = false
		for _, patchNPC in CollectionService:GetTagged("PatchNPC") do
			local result = checkModel(patchNPC)
			if result then
				found = true
				break
			end
		end
		if not found then
			local connection, nPCRemovedConnection2
			connection = CollectionService:GetInstanceAddedSignal("PatchNPC"):Connect(function(instance)
				local result = checkModel(instance)
				if result then
					connection:Disconnect()
					nPCRemovedConnection2:Disconnect()
				end
			end)
			nPCRemovedConnection2 = NPCRegistry.NPCRemoved:Connect(function(p)
				if p == v2 then
					connection:Disconnect()
					nPCRemovedConnection2:Disconnect()
					retire() -- inferred equivalent call
				end
			end)
		end
	end
	if not isServer then
		function v:FleshShot(p, p2: number?)
			local success, result = pcall(predictDamageNumber, p, p2)
			if not success then
				warn("[CompatibilityPatcher] Damage number failed: " .. tostring(result))
			end
		end
	end

	function v:Kill(p, p2)
		if self.IsDead or self.DontKill then
			return
		end
		self.IsDead = true
		self.Died:Fire(p, p2)
		if isServer then
			pcall(function()
				require(game:GetService("ServerScriptService").common.ZS_Server.Util.SignalTable).NPCDiedCompat:Fire(
					p,
					p2,
					false,
					self.Model.Name,
					{},
					self
				)
			end)
		end
	end

	function v:ClientShot(p)
		if self.Immune then return end
		local hitreg_Util = Hitreg_Util(self, p)

		return hitreg_Util
	end

	function v:SyncHealthBounds(hp: number, maxHP: number)
		self.HP = hp
		self.MaxHP = maxHP
		self.HealthChanged:Fire(hp)
		if isServer then
			CompatEvent:FireAllClients({
				Type = "UpdateHealth",
				UID = self.UID,
				HP = hp,
				MaxHP = maxHP,
			})
		end
	end

	function v:ChangeHealth(p: number)
		if p < 0 and self.HitProof then
			return
		end
		local hp = self.HP
		self.HP = math.max(self.HP + p, if self.DontKill then 1 else 0)
		if self.HP ~= hp then
			self.HealthChanged:Fire(self.HP)
		end
		CompatEvent:FireAllClients({
			Type = "UpdateHealth",
			UID = v.UID,
			HP = v.HP,
		})
	end

	function v:ClientChangeHealth() end

	function v:Hit(startPos: Vector3, p: string, config, prevHit, p2)
		if self._Destroyed or self.IsDead or self.Immune then return end
		if self.HitProof then
			if p2 and self.Rollback then
				self.Rollback(p2)
			end
			return 0
		end
		local hp = self.HP
		local hitreg_Util = Hitreg_Util(self, {
			startPos = startPos,
			weapon = { Config = config },
			prevHit = prevHit,
			shooter = p2,
		}, p)
		if self._Destroyed or self.IsDead then return end
		self.LastShotBy = p2
		if self.HP <= 0 then
			self:Kill(p2, hitreg_Util.HitHeadshot)
		elseif config.OnHitEffect then
			local clone = table.clone(config.OnHitEffect)
			clone.Owner = p2
			clone.wepID = ItemData:GetItemIdFromName(config.WeaponName)
			self:ApplyEffect(clone.Effect, clone)
		end

		v.PlayerHurtNPC:Fire(self.HP, hp - self.HP, hp, p2, hitreg_Util)
		return hp - self.HP, hitreg_Util
	end

	return v
end

if isServer then
	game.Players.PlayerAdded:Connect(function(player)
		for k, v in dict do
			v.HP = k.HP
			v.MaxHP = k.MaxHP
			CompatEvent:FireClient(player, v)
		end
	end)
else
	CompatEvent:SetClientListener(function(data)
		if data then
			if data.Type == "Add" then
				CompatibilityPatcher:Create(nil, data.Name, data.HP, data.UID, data.MaxHP)
			elseif data.Type == "UpdateHealth" then
				local npc = NPCRegistry:GetNPC(data.UID)
				if npc then
					npc:SyncHealthBounds(data.HP, data.MaxHP or npc.MaxHP)
				end
			elseif data.Type == "ChangeMovementState" then
				local npc = NPCRegistry:GetNPC(data.UID)
				if npc then
					npc.MovementStateChanged:Fire(data.StateKey, data.Value)
				end
			elseif data.Type == "Killable" then
				local npc = NPCRegistry:GetNPC(data.UID)
				if npc then
					npc:SetKillable(data.isKillable)
				end
			end
		end
	end)
end

return CompatibilityPatcher