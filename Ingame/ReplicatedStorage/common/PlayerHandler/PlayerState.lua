local common = game.ReplicatedStorage.common
local redEvents = game.ReplicatedStorage.common.RedEvents
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TableKit = require(common.TableKit)
local Signal = require(common.Signal)
local StatusEffects = require("./StatusEffects")
local StatusCore = require(common.StatusCore)

local StatusEffectsEvent = require(redEvents.Framework.StatusEffectsEvent)

local SkillTreeData
if game:GetService("RunService"):IsServer() then
	SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
end

local v = true
local isServer = game:GetService("RunService"):IsServer()
local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local isLobby = workspace.Values.IsLobby.Value

local PlayerStateEvent = require(redEvents.Framework.PlayerStateEvent)
local valuesByKey = {}

local list = {
	Sprinting = false,
	Crouching = false,
	Proning = false,
	Sliding = false,
	Vaulting = false,
	Jogging = false,
	Diving = false,
	Aiming = false,
	Equipped = false,
	WepId = false,
	SecondaryEquipped = false,
	SecondaryWepId = false,
	QuickSwapActive = false,
	DualWieldActive = false,
	OffHandActive = false,
	OffHandEquipped = false,
	OffHandWepId = false,
	LastHit = os.clock(),
	PreviousDamage = 0,
	ImmunityTime = 0.05,
	HP = 100,
	MaxHP = 100,
	GodMode = false,
	Invisible = false,
	GrappledBy = false,
	Aggro = 0,
	IsDead = false,
	IsDowned = false,
	InSwanSong = false,
	SwanSongEndTime = 0,
	SwanSongUsed = false,
	SpartanShield = 0,
	SpartanShieldMax = 0,
	SpartanShieldRegenDelay = 5,
	SpartanShieldRegenMult = 1,
	SpartanLastHitTime = 0,
	SecondWindDamage = 0,
	SecondWindMaxDamage = 500,
	SecondWindUsed = false,
	IsFocused = false,
	InstantKill = false,
	BeingRevived = false,
	Blocking = false,
	Charging = false,
	EquippedGun = false,
	BlockingStart = os.clock(),
}
local list2 = {
	Sprinting = "boolean",
	Crouching = "boolean",
	Proning = "boolean",
	Sliding = "boolean",
	Vaulting = "boolean",
	Jogging = "boolean",
	Diving = "boolean",
	Aiming = "boolean",
	Charging = "boolean",
	Blocking = "boolean",
	QuickSwapActive = "boolean",
	DualWieldActive = "boolean",
	SecondaryEquipped = "string_or_false",
	SecondaryWepId = "string_or_false",
	OffHandActive = "boolean",
	OffHandEquipped = "string_or_false",
	OffHandWepId = "string_or_false",
}
local _ = {
	Equipped = true,
	WepId = true,
}

local set = {
	Invisible = true,

	InSwanSong = true,
	SwanSongEndTime = true,
}

local PlayerState = {}
local object = setmetatable({}, { __mode = "k" })

function PlayerState.SetDamageFilter(key, damageFilter)
	object[key] = damageFilter
end

PlayerState.StateAdded = Signal.new()

function PlayerState:__index(key)
	local result = rawget(self, key)
	if list[key] ~= nil then
		return rawget(self, "Properties")[key]
	elseif result ~= nil then
		return result
	elseif PlayerState[key] then
		return PlayerState[key]
	end
	error(("%q is not a valid member of playerState"):format(tostring(key)), 2)
end

function PlayerState:__newindex(key, value)
	local result = rawget(self, key)
	if list[key] ~= nil then
		self:_SetProperty(key, value, not isServer)
	elseif result ~= nil then
		self[key] = value
	else
		PlayerState[key] = value
	end
	return self
end

function PlayerState.new(player, properties)
	if valuesByKey[player] then
		return valuesByKey[player]
	end
	assert(player ~= nil, "PlayerState requires player parameter")
	local self = {
		Player = player,
		Properties = properties or TableKit.DeepCopy(list),
		_Events = {},
	}

	self.StatusEffects = StatusEffects.new(player)

	setmetatable(self, PlayerState)

	rawset(self, "HPChanged", self:GetPropertyChangedSignal("HP"))
	rawset(self, "HealthChanged", self:GetPropertyChangedSignal("HP"))
	rawset(self, "Died", Signal.new())
	rawset(self, "Downed", Signal.new())

	rawset(self, "Damaged", Signal.new())

	self:GetPropertyChangedSignal("IsDead"):Connect(function(flag: boolean)
		if flag then
			self.Died:Fire()
		end
	end)
	self:GetPropertyChangedSignal("IsDowned"):Connect(function(flag: boolean)
		if flag then
			self.Downed:Fire()
		end
	end)

	rawset(self, "StatusContainer", StatusCore.containerFor(self))

	if isServer then
		PlayerStateEvent:FireAllClientsExcept(player, createAddPacket(self))
	end

	valuesByKey[player] = self

	PlayerState.StateAdded:Fire(self)
	StatusEffects.StateAdded:Fire(self)

	return self
end

function PlayerState:CopyState(p)
	for k in list do
		if k ~= "StatusEffects" and not set[k] then
			self[k] = p.Properties[k]
		end
	end
	self.StatusEffects:CopyEffects(p.StatusEffects)
end

function PlayerState:RestoreMatchLife(p, kind: string, p2, revivesLeft, usedAED)
	assert(isServer, "Server only")
	for _, key in {
		"MaxHP", "SpartanShieldMax", "SpartanShield", "SpartanLastHitTime", "SwanSongUsed",
		"SecondWindDamage", "SecondWindUsed", "LastHit", "PreviousDamage",
	} do
		self[key] = p[key]
	end
	self:_SetProperty("HP", if kind == "standing" then p.HP else 0, false, nil, true)
	self.IsDead = kind == "dead"
	self.IsDowned = kind == "down"
	if self.IsDowned then
		self:ApplyStatus("Downed", p2, true)
	elseif self.StatusEffects.EffectObjects.Downed then
		self.StatusEffects.EffectObjects.Downed:Deactivate()
	elseif revivesLeft ~= nil or usedAED then
		local downed = game.ReplicatedStorage.common.StatusEffects.Common.Downed
		self.StatusEffects.EffectObjects.Downed = require(downed).new(self.StatusEffects)
	end
	local downed = self.StatusEffects.EffectObjects.Downed
	if downed then
		downed._RevivesLeft = revivesLeft or downed._RevivesLeft
		downed._UsedAED = usedAED or false
		if self.IsDowned then task.defer(downed.RefreshSelfPrompt, downed) end
	end
end

function PlayerState.SetPeerReplicationEnabled(peerReplicationEnabled: boolean)
	v = peerReplicationEnabled
end

function PlayerState:ApplyStatus(p: string, ...)
	if isServer then
		self.StatusEffects:Apply(p, ...)
	end
end

function PlayerState:Heal(p: number)
	if isServer then
		self.HP = math.clamp(self.HP + p, 0, self.MaxHP)
	end
end

function PlayerState:RefreshMaxHP()
	if not isServer or not SkillTreeData then return end

	local maxHPMult = SkillTreeData.getMaxHPMult(self.Player)
	local scaledMaxHPMult = math.floor(100 * maxHPMult)
	local maxHP = self.MaxHP

	if scaledMaxHPMult ~= maxHP then
		local flag = maxHP <= self.HP
		self.MaxHP = scaledMaxHPMult

		if flag then
			self.HP = scaledMaxHPMult
		end

		local character = self.Player.Character
		if character then
			local characterMaxHP = character:FindFirstChild("MaxHP")
			local hp = character:FindFirstChild("HP")
			if characterMaxHP and characterMaxHP:IsA("NumberValue") then
				characterMaxHP.Value = scaledMaxHPMult
			end
			if hp and hp:IsA("NumberValue") then
				hp.Value = self.HP
			end
		end

		if _G.plrDictionary and _G.plrDictionary[self.Player] then
			local entry = _G.plrDictionary[self.Player]
			if entry.MaxHealth then
				entry.MaxHealth.Value = scaledMaxHPMult
			end
			if entry.Health then
				entry.Health.Value = self.HP
			end
		end

		self.Player:SetAttribute("Skill_MaxHP", scaledMaxHPMult)
		self.Player:SetAttribute("Skill_CurrentHP", self.HP)

		print(`[PlayerState] {self.Player.Name} MaxHP updated: {maxHP} -> {scaledMaxHPMult}`)
	end
end

function PlayerState:RefreshSpartanShield()
	if not isServer or not SkillTreeData then return end

	local theSpartan = SkillTreeData.hasTheSpartan(self.Player)
	if theSpartan then
		self.SpartanShieldMax = 50
		self.SpartanShield = 50
		self.SpartanLastHitTime = 0
		print(`[PlayerState] {self.Player.Name} Spartan Shield initialized: {50}`)
	else
		self.SpartanShieldMax = 0
		self.SpartanShield = 0
	end
end

function PlayerState:ResetSecondWind()
	if not isServer then return end
	self.SecondWindDamage = 0
end

function PlayerState:AddSecondWindDamage(amount: number): boolean
	if not isServer or not SkillTreeData then return false end
	if not self.IsDowned then return false end

	local secondWind = SkillTreeData.hasSecondWind(self.Player)
	if not secondWind then return false end
	if self.SecondWindUsed then return false end

	self.SecondWindDamage += amount

	if self.SecondWindDamage >= self.SecondWindMaxDamage then
		self.SecondWindDamage = 0
		self.IsDowned = false
		self.HP = math.floor(self.MaxHP * 0.25)

		self.SecondWindUsed = true

		self.PreviousDamage = math.huge
		self.LastHit = math.max(self.LastHit, os.clock() + 5)

		for _, v in StatusCore.getByTag(self, StatusCore.Tags.Ailment) do
			StatusCore.remove(self, v.Name)
		end
		local character = self.Player.Character
		if character then
			local forceField = Instance.new("ForceField")
			forceField.Parent = character
			game:GetService("Debris"):AddItem(forceField, 5)
		end

		print(`[PlayerState] {self.Player.Name} triggered Second Wind self-revive!`)
		return true
	end

	return false
end

function PlayerState:UpdateSpartanShield(dt: number)
	if not isServer then return end
	if self.SpartanShieldMax <= 0 then return end
	if self.SpartanShield >= self.SpartanShieldMax then return end
	if self.IsDowned or self.IsDead then return end

	local elapsed = os.clock() - self.SpartanLastHitTime
	if elapsed >= self.SpartanShieldRegenDelay then
		local product = self.SpartanShieldMax / 3 * self.SpartanShieldRegenMult
		local spartanShield = self.SpartanShield
		self.SpartanShield = math.min(self.SpartanShield + product * dt, self.SpartanShieldMax)

		if spartanShield == 0 and self.SpartanShield > 0 then
			PlayerStateEvent:FireAllClients({
				Type = "ShieldRegenStart",
				Player = self.Player,
			})
		end
	end
end

function PlayerState:Damage(previousDamage: number, data, flag: boolean?, flag2: boolean?): boolean
	if isServer then
		if self.HP <= 0 or self.GodMode then
			return false
		end
		local grappledBy = self.GrappledBy
		if grappledBy and not (flag or data and data.damageUID == grappledBy) then
			return false
		end

		local fromStatus = data and data.fromStatus

		local v = fromStatus or data and data.skipImmunity

		if not v and os.clock() < self.LastHit and previousDamage <= self.PreviousDamage then
			return false
		end

		if flag then
			self.InstantKill = true
		end

		local _ = self.ImmunityTime * math.min(4, GameState.Data.Variables.PlayerDamageTaken)

		if not v then
			self.LastHit = os.clock() + self.ImmunityTime
			self.PreviousDamage = previousDamage
		end

		previousDamage *= if not flag2 then GameState.Data.Variables.PlayerDamageTaken else 1

		previousDamage *= StatusCore.getStatMult(self, "DamageTakenMult")

		if not flag and not flag2 and SkillTreeData then
			local damageReductionMult = SkillTreeData.getDamageReductionMult(self.Player)
			previousDamage *= damageReductionMult
		end

		local fn = object[self.Player]
		if fn and not flag then
			previousDamage = fn(previousDamage, self, flag2 == true)
		end

		if previousDamage ~= previousDamage then
			print("NaN HP detected!")
			previousDamage = 0
		end

		local v2 = 0
		if not flag and self.SpartanShieldMax > 0 then
			self.SpartanLastHitTime = os.clock()

			if self.SpartanShield > 0 and (not data or not data.ignoreShield) then
				v2 = math.min(self.SpartanShield, previousDamage)
				self.SpartanShield -= v2
				previousDamage -= v2
			end
		end

		self.HP = math.clamp(self.HP - previousDamage, 0, self.MaxHP)
		self.Damaged:Fire(self.HP, previousDamage, data, v2)
		local v3 = data

		if fromStatus and type(data.source) == "table" then
			v3 = table.clone(data)
			v3.source = nil
		end
		PlayerStateEvent:FireAllClients({
			Type = "Damaged",
			Player = self.Player,
			Data = { self.HP, previousDamage, v3, v2, self.SpartanShield },
		})
		return true
	end
	return false
end

function PlayerState:GetPropertyChangedSignal(propertyName: string)
	assert(list[propertyName] ~= nil, ("PlayerState has no property '%s'"):format(propertyName))
	if not self._Events[propertyName] then
		self._Events[propertyName] = Signal.new()
	end
	return self._Events[propertyName]
end

function PlayerState:GetStatusChangedSignal(propertyName: string)
	return self.StatusEffects:GetPropertyChangedSignal(propertyName)
end

function PlayerState:Destroy()
	valuesByKey[self.Player] = nil
	rawset(self, "_Destroyed", true)

	self.Died:DisconnectAll()
	self.Downed:DisconnectAll()
	self.Damaged:DisconnectAll()
	for _, event in self._Events do
		event:DisconnectAll()
	end
	self.StatusEffects:Destroy()
	StatusCore.destroyContainer(self)
end

function PlayerState:_SetProperty(index: string, value, flag: boolean?, p, flag2: boolean?)
	if list[index] ~= nil then
		assert(
			index ~= "StatusEffects",
			"Can't set StatusEffects property, please modify the StatusEffects object instead"
		)
		local property = self.Properties[index]
		if property == value then
			return
		end
		self.Properties[index] = value

		local event = self._Events[index]
		if event then
			event:Fire(value, property)
		end

		if isServer then
			if index == "Blocking" then
				self.BlockingStart = if value then os.clock() else false
			elseif index == "HP" and not flag2 and self.HP == 0 then
				if isLobby and not self.InstantKill then
					if not rawget(self, "Revival") then
						rawset(self, "Revival", true)
						task.spawn(function()
							task.wait(1)
							repeat
								task.wait()
								self.HP += 1
							until self.HP >= (self.MaxHP or 100)
							self.HP = self.MaxHP
							rawset(self, "Revival", nil)
						end)
					end
				else
					local downed = self.StatusEffects.Downed
					if self.InstantKill or downed and downed._RevivesLeft and downed._RevivesLeft <= 0 then
						self.IsDead = true
						self.InstantKill = false
						if downed then
							downed:ResetRunState()
						end
					else
						local swanSong = SkillTreeData and SkillTreeData.hasSwanSong(self.Player)
						if swanSong and not self.InSwanSong and not self.SwanSongUsed then
							self.InSwanSong = true
							self.SwanSongUsed = true
							self.SwanSongEndTime = workspace:GetServerTimeNow() + 4
							self.HP = 1

							task.spawn(function()
								task.wait(4)
								if self.InSwanSong and not rawget(self, "_Destroyed") then
									self.InSwanSong = false
									self.SwanSongEndTime = 0
									self.HP = 0
								end
							end)
						elseif self.InSwanSong then
							self.HP = 1
						else
							local downedTimeMult = SkillTreeData and SkillTreeData.getDownedTimeMult(self.Player) or 1
							self:ApplyStatus("Downed", 30 * downedTimeMult)
							self.IsDowned = true

							self:ResetSecondWind()
						end
					end
				end
			end

			if v or not p then
				local v2 = {
					Type = "PropertyChanged",
					Player = self.Player,
					Index = index,
					Value = value,
				}
				if p then
					PlayerStateEvent:FireAllClientsExcept(p, v2)
				else
					PlayerStateEvent:FireAllClients(v2)
				end
			end
		elseif flag and list2[index] ~= nil then
			PlayerStateEvent:FireServer({
				Type = "PropertyChanged",
				Index = index,
				Value = value,
			})
		end
	end
end

function createAddPacket(p)
	return {
		Type = "Add",
		Player = p.Player,
		Properties = p.Properties,
	}
end

local function isValidPropertyType(value, kind: string): boolean -- 1 equivalent call inferred from this helper
	if kind == "string_or_false" then
		return typeof(value) == "string" or value == false
	end
	return typeof(value) == kind
end

StatusCore.setPlayerStateResolver(function(key)
	return valuesByKey[key]
end)

if isServer then
	PlayerStateEvent:SetServerListener(function(player, data)
		if data then
			local kind = data.Type
			if kind == "PropertyChanged" then
				local item = list2[data.Index]
				local value = valuesByKey[player]
				if item and isValidPropertyType(data.Value, item) and value then -- inferred equivalent call
					value:_SetProperty(data.Index, data.Value, nil, player)
				end
			end
		else
			for _, value in valuesByKey do
				PlayerStateEvent:FireClient(player, createAddPacket(value))
			end

			for _, value in valuesByKey do
				local effectObjects = value.StatusEffects and value.StatusEffects.EffectObjects
				if effectObjects then
					for status, effectObject in effectObjects do
						if not effectObject.Inactive then
							StatusEffectsEvent:FireClient(player, {
								Type = "StatusApplied",
								Player = value.Player,
								Status = status,
								Params = effectObject:Serialize(),
							})
						end
					end
				end
			end
		end
	end)
else
	PlayerStateEvent:SetClientListener(function(data)
		if data then
			local kind = data.Type
			if kind == "Add" then
				local value = valuesByKey[data.Player]
				if value then
					for k, property in data.Properties do
						if value.Properties[k] ~= property then
							value:_SetProperty(k, property)
						end
					end
				else
					PlayerState.new(data.Player, data.Properties)
				end
			elseif kind == "PropertyChanged" then
				local value = valuesByKey[data.Player]
				if value then
					value:_SetProperty(data.Index, data.Value)
				end
			elseif kind == "Damaged" then
				local value = valuesByKey[data.Player]
				if value then
					local v, v2, v3 = unpack(data.Data)
					value.Damaged:Fire(v, v2, v3)
				end
			end
		end
	end)

	PlayerStateEvent:FireServer()
end

return PlayerState