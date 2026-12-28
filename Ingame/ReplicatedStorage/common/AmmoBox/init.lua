local common = game.ReplicatedStorage.common
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local redEvents = game.ReplicatedStorage.common.RedEvents
local Sounds = script.Sounds

local ProximityPromptZS = require(common.ProximityPromptZS)
local Signal = require(common.Signal)
local WepHandler

local valuesByKey = {}
local isServer = game:GetService("RunService"):IsServer()
local AmmoBox = require(redEvents.General.AmmoBox)

if isServer then
	WepHandler = require("@game/ServerStorage/common/WepHandler")
end

local AmmoBox2 = {}

local set = {
	UseLimit = true,
	RefillTime = true,
	InteractPart = true,
	Uses = true,
}
function AmmoBox2.ResetAll() end

function AmmoBox2:__index(key)
	local result = rawget(self, key)
	if set[key] then
		return rawget(self, "Properties")[key]
	elseif result ~= nil then
		return result
	end
	return AmmoBox2[key]
end

function AmmoBox2:__newindex(key, value)
	local result = rawget(self, key)
	if set[key] then
		self:_SetProperty(key, value)
	elseif result ~= nil then
		self[key] = value
	else
		AmmoBox2[key] = value
	end
	return self
end

function AmmoBox2.new(properties, identifier: string?)
	if isServer then
		local useLimit = properties:FindFirstChild("UseLimit")
		local refillTime = properties:FindFirstChild("RefillTime")
		local interact = properties:FindFirstChild("Interact")
		assert(interact, 'Missing "Interact" Part')

		if not interact:FindFirstChild("Ammo") then
			Sounds.Ammo:Clone().Parent = interact
		end

		identifier = HttpService:GenerateGUID(false)
		CollectionService:AddTag(interact, identifier)

		local properties2 = {
			UseLimit = if useLimit then useLimit.Value else 3,
			RefillTime = if refillTime then refillTime.Value else 15,
			InteractPart = interact,
		}

		local self = {
			_Identifier = identifier,
			Properties = properties2,
			PlayerUses = {},
		}

		self.Used = Signal.new()

		valuesByKey[identifier] = self
		sendAddPacket(game.Players:GetPlayers(), identifier, properties2)

		return setmetatable(self, AmmoBox2)
	end

	if not properties.InteractPart then
		properties.InteractPart = getUnreplicatedPart(identifier)
	end
	properties.Uses = properties.UseLimit

	local self = {
		_Identifier = identifier,
		Properties = properties,
		_CoolingDown = false,
	}

	self.Used = Signal.new()
	self.CooldownStarted = Signal.new()
	self.CooldownFinished = Signal.new()

	local proximityPromptZS = ProximityPromptZS.new({
		ActionText = "REFILL",
		ObjectText = "",
		Part = properties.InteractPart,
		Obstructable = false,
		Range = 7,
		Enabled = true,
		LocalOnly = true,
	})
	self._Prompt = proximityPromptZS
	AmmoBox2._UpdateUseText(self)

	proximityPromptZS.Triggered:Connect(function()
		if properties.Replenishing then
			Sounds.Error:Play()
		else
			properties.Replenishing = true
			AmmoBox:FireServer({
				Type = "RequestRefill",
				Identifier = identifier,
			})
			self.Used:Fire(game.Players.LocalPlayer)

			properties.Uses -= 1
			AmmoBox2._UpdateUseText(self)

			if properties.Uses > 0 then
				self.CooldownStarted:Fire()
				self._CoolingDown = true
				local refillTime = math.floor(properties.RefillTime)
				proximityPromptZS.ActionText = "COOLDOWN... " .. refillTime
				repeat
					task.wait(1)
					refillTime -= 1
					proximityPromptZS.ActionText = "COOLDOWN... " .. refillTime
				until refillTime <= 0 or not properties.Replenishing
				proximityPromptZS.ActionText = "REFILL"
				properties.Replenishing = false
				self._CoolingDown = false
				self.CooldownFinished:Fire()
			else
				proximityPromptZS.ActionText = "EMPTY"
			end
		end
	end)

	valuesByKey[identifier] = self

	return setmetatable(self, AmmoBox2)
end

function AmmoBox2:GiveAmmo(key)
	local useLimit = self.PlayerUses[key] or self.UseLimit
	if useLimit > 0 then
		useLimit -= 1
		self.PlayerUses[key] = useLimit
		self.InteractPart.Ammo:Play()
		WepHandler:RefillAmmo(key)
		self.Used:Fire(key)
	end
end

function AmmoBox2:Reset()
	if isServer then
		valuesByKey[self._Identifier].PlayerUses = {}
		valuesByKey[self._Identifier]._SetProperty(self, "Uses", self.UseLimit)
	end
end

function AmmoBox2:Destroy()
	if isServer then
		valuesByKey[self._Identifier] = nil
		self.Used:DisconnectAll()
	end
end

function AmmoBox2:_UpdateUseText()
	self._Prompt.ObjectText = ("AMMO %d/%d USES"):format(self.Properties.Uses, self.Properties.UseLimit)
end

function AmmoBox2:_SetProperty(key: string, value)
	if set[key] then
		self.Properties[key] = value

		if isServer then
			AmmoBox:FireAllClients({
				Type = "PropertyChanged",
				Identifier = self._Identifier,
				Index = key,
				Value = value,
			})
		elseif key == "UseLimit" then
			self:_UpdateUseText()
		elseif key == "Uses" then
			self:_UpdateUseText()
			self._Prompt.ActionText = "REFILL"
			self.Properties.Replenishing = false
		end
	end
end

function init()
	if isServer then
		function AmmoBox2.ResetAll()
			for _, value in valuesByKey do
				value:Reset()
			end
		end
		AmmoBox:SetServerListener(function(p, p2)
			if p2 then
				if p2.Type == "RequestRefill" then
					local value = valuesByKey[p2.Identifier]
					if value then
						value:GiveAmmo(p)
					end
				end
			else
				for k, value in valuesByKey do
					sendAddPacket({ p }, k, value)
				end
			end
		end)
	else
		AmmoBox:SetClientListener(function(data)
			if data then
				if data.Type == "Add" then
					AmmoBox2.new({
						UseLimit = data.UseLimit,
						RefillTime = data.RefillTime,
						InteractPart = data.InteractPart,
					}, data.Identifier)
				elseif data.Type == "PropertyChanged" then
					local value = valuesByKey[data.Identifier]
					if value then
						value:_SetProperty(data.Index, data.Value)
					end
				end
			end
		end)

		AmmoBox:FireServer()
	end
end

function sendAddPacket(p, identifier, data)
	AmmoBox:FireClients(p, {
		Type = "Add",
		Identifier = identifier,
		UseLimit = data.UseLimit,
		RefillTime = data.RefillTime,
		InteractPart = data.InteractPart,
	})
end

function getUnreplicatedPart(tag: string)
	local unreplicatedPart = CollectionService:GetTagged(tag)[1]
	while unreplicatedPart == nil do
		unreplicatedPart = CollectionService:GetInstanceAddedSignal(tag):Wait()
	end
	return unreplicatedPart
end

init()

return AmmoBox2