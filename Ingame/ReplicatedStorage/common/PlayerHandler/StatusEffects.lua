local Players = game:GetService("Players")

local common = game.ReplicatedStorage.common
local redEvents = game.ReplicatedStorage.common.RedEvents

local TableKit = require(common.TableKit)
local Signal = require(common.Signal)

local byPlayer = {}
local statusEffectsByChildName = {}
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local isServer = game:GetService("RunService"):IsServer()
local StatusEffectsEvent = require(redEvents.Framework.StatusEffectsEvent)
local set = { Downed = true }

local StatusEffects = { StateAdded = Signal.new() }

function StatusEffects:__index(key)
	local result = rawget(self, key)
	if self.EffectObjects[key] ~= nil then
		if self.EffectObjects[key].Inactive then
			return false
		end
		return self.EffectObjects[key]
	end
	if result ~= nil then
		return result
	elseif StatusEffects[key] then
		return StatusEffects[key]
	elseif set[key] then
		return nil
	end

	return nil
end

function StatusEffects.new(player, _)
	local self = {
		Player = player,
		_Events = {},
		EffectObjects = {},
	}

	setmetatable(self, StatusEffects)
	byPlayer[player] = self

	for childName, _ in set do
		local statusEffect = ReplicatedStorage.common.StatusEffects:FindFirstChild(childName, true)
		statusEffectsByChildName[childName] = statusEffect
		require(statusEffect)
	end

	return self
end

function StatusEffects:CopyEffects(p)
	for k in self.EffectObjects do
		self:RemoveStatus(k)
	end
	for k, effectObject in p.EffectObjects do
		local statusModule = getStatusModule(k)
		local effectObject2 = require(statusModule).new(self)
		self.EffectObjects[k] = effectObject2
		effectObject2:CopyStatus(effectObject, self)
	end
end

function StatusEffects:Apply(status: string, ...)
	if self.EffectObjects[status] then
		if self.EffectObjects[status].Apply then
			self.EffectObjects[status]:Apply(self, ...)
		end
	else
		local statusModule = getStatusModule(status)
		self.EffectObjects[status] = require(statusModule).new(self)
		self.EffectObjects[status]:Apply(self, ...)
	end

	local event = self._Events[status]
	if event then
		event:Fire(self[status])
	end

	if isServer then
		StatusEffectsEvent:FireAllClients({
			Type = "StatusApplied",
			Player = self.Player,
			Status = status,
			Params = { ... },
		})
	end
end

function StatusEffects:RemoveStatus(status: string)
	local effectObject = self.EffectObjects[status]
	if effectObject then
		effectObject:Destroy()
		self.EffectObjects[status] = nil
	end
	if isServer then
		StatusEffectsEvent:FireAllClients({
			Type = "StatusRemoved",
			Player = self.Player,
			Status = status,
		})
	end
end

function StatusEffects:Update(p: number)
	for _, effectObject in self.EffectObjects do
		if not effectObject.Inactive and effectObject.Update then
			effectObject:Update(p)
		end
	end
end

function StatusEffects:Destroy()
	byPlayer[self.Player] = nil
	rawset(self, "_Destroyed", true)
	for _, effectObject in self.EffectObjects do
		effectObject:Destroy()
	end

	for _, event in self._Events do
		event:DisconnectAll()
	end
end

function getStatusModule(childName: string)
	local statusEffect = statusEffectsByChildName[childName]
		or ReplicatedStorage.common.StatusEffects:FindFirstChild(childName, true)
	assert(statusEffect, ("Status Module %s does not exist"):format(childName))
	if not statusEffectsByChildName[childName] then
		statusEffectsByChildName[childName] = statusEffect
	end
	return statusEffect
end

if isServer then return StatusEffects end

local byPlayer2 = {}
local playerSet = {}

local function handlePacket(data, object)
	local kind = data.Type
	if kind == "StatusApplied" then
		object:Apply(data.Status, unpack(data.Params or {}))
	elseif kind == "StatusRemoved" then
		object:RemoveStatus(data.Status)
	end
end

local function tryFlushPending(player) -- 1 equivalent call inferred from this helper
	local object = byPlayer[player]
	if not object then return end
	if not playerSet[player] then
		return
	end

	local entry = byPlayer2[player]
	if entry then
		for _, data in entry do
			handlePacket(data, object)
		end
		byPlayer2[player] = nil
	end
end

local function newPacket(data)
	if not data then
		return
	end
	local player = data.Player

	local object = byPlayer[player]
	local entry = playerSet[player]
	if object and entry then
		handlePacket(data, object)
	else
		byPlayer2[player] = byPlayer2[player] or {}
		table.insert(byPlayer2[player], data)
	end
end

StatusEffectsEvent:SetClientListener(newPacket)

StatusEffects.StateAdded:Connect(function(p)
	playerSet[p.Player] = true
	tryFlushPending(p.Player) -- inferred equivalent call
end)

Players.PlayerRemoving:Connect(function(player)
	byPlayer2[player] = nil
	playerSet[player] = nil
end)

return StatusEffects