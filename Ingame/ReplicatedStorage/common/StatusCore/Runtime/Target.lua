local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local DamageNumbers = require(script.Parent.DamageNumbers)
local Types = require(script.Parent.Parent.Types)

local isServer = RunService:IsServer()

local Target = {}

function Target.resolveSourcePlayer(value)
	if typeof(value) == "Instance" and value:IsA("Player") then
		return value
	end
	if type(value) == "table" then
		local result = rawget(value, "_state")
		if result then
			return rawget(result, "Player")
		end
		if rawget(value, "_npc") then
			return nil
		end
		local result2 = rawget(value, "Player")
		if result2 and typeof(result2) == "Instance" then
			return result2
		end
	end
	return nil
end

local NpcTarget = {}
NpcTarget.__index = NpcTarget

function NpcTarget.new(npc)
	return setmetatable({ _npc = npc }, NpcTarget)
end

function NpcTarget:GetKind(): string
	return "NPC"
end
function NpcTarget:GetId()
	return self._npc.UID
end
function NpcTarget:GetEntity()
	return self._npc
end
function NpcTarget:GetDiedSignal()
	return self._npc.Died
end

function NpcTarget:IsDead(): boolean
	local npc = self._npc
	return npc.IsDead == true or npc._Destroyed == true or npc.HP ~= nil and npc.HP <= 0
end

function NpcTarget:GetAttachment()
	local npc = self._npc
	if npc.HRP and npc.HRP.Parent then
		return npc.HRP
	end
	local model = npc.Model
	if model then
		return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model.PrimaryPart
	end
	return nil
end

function NpcTarget:DealStatusDamage(value, amount: number, data): number
	if not isServer then
		return 0
	end
	local npc = self._npc
	if npc.Immune or self:IsDead() then
		return 0
	end

	local hp = npc.HP or 0

	local function creditablePlayer(value) -- 2 equivalent calls inferred from this helper
		local sourcePlayer = Target.resolveSourcePlayer(value)
		return if sourcePlayer and sourcePlayer.Parent == Players then sourcePlayer else nil
	end
	local sourcePlayer = Target.resolveSourcePlayer(value)

	local shares = data and data.shares
	if shares and npc.DealSplitDamage then
		local sum = 0
		for _, share in shares do
			sum += share.Weight
		end
		local creditablePlayer2 = creditablePlayer(value) -- inferred equivalent call
		local list = {}
		local dict = {}
		local byPlayer = {}
		local currentCreditablePlayer, v = creditablePlayer2, -1
		for _, share in shares do
			local player = creditablePlayer(share.Source) -- inferred equivalent call
			if player and sum > 0 and share.Weight > 0 then
				local text = tostring(player.UserId) .. "/" .. tostring(share.WepID)
				local v2 = dict[text]
				if not v2 then
					v2 = { Player = player, WepID = share.WepID, Fraction = 0 }
					dict[text] = v2
					table.insert(list, v2)
				end
				v2.Fraction += share.Weight / sum

				byPlayer[player] = (byPlayer[player] or 0) + share.Weight / sum
				if not creditablePlayer2 and v < byPlayer[player] then
					currentCreditablePlayer = player
					v = byPlayer[player]
				end
			end
		end

		if #list > 0 then
			npc:DealSplitDamage(amount, list, currentCreditablePlayer)
			local clamped = math.max(0, hp - (npc.HP or 0))
			if not data or not data.simulated then
				DamageNumbers.Report(npc.UID, data and data.statusName, clamped)
			end
			return clamped
		end
	end

	if sourcePlayer and npc.DealDamage then
		npc:DealDamage(sourcePlayer, amount, data and data.wepID)
	else
		npc:ChangeHealth(-amount)
		if (npc.HP or 0) <= 0 and npc.Kill then
			npc:Kill(sourcePlayer)
		end
	end

	local clamped = math.max(0, hp - (npc.HP or 0))
	if not data or not data.simulated then
		DamageNumbers.Report(npc.UID, data and data.statusName, clamped)
	end
	return clamped
end

function NpcTarget:HealFromStatus(_, p: number, _): number
	if not isServer then
		return 0
	end
	local npc = self._npc
	local hp = npc.HP or 0
	npc:ChangeHealth(p)
	return math.max(0, (npc.HP or 0) - hp)
end

local PlayerTarget = {}
PlayerTarget.__index = PlayerTarget

function PlayerTarget.new(state)
	return setmetatable({ _state = state }, PlayerTarget)
end

function PlayerTarget:GetKind(): string
	return "Player"
end
function PlayerTarget:GetId()
	return self._state.Player
end
function PlayerTarget:GetEntity()
	return self._state
end
function PlayerTarget:GetDiedSignal()
	return self._state.Died
end

function PlayerTarget:IsDead(): boolean
	return self._state.IsDead == true or self._state.HP ~= nil and self._state.HP <= 0
end

function PlayerTarget:GetAttachment()
	local character = self._state.Player.Character
	return character and character:FindFirstChild("HumanoidRootPart")
end

function PlayerTarget:DealStatusDamage(source, amount: number, p): number
	if not isServer then
		return 0
	end
	local state = self._state
	local hp = state.HP or 0
	state:Damage(amount, { statusName = p and p.statusName, source = source, fromStatus = true })
	return math.max(0, hp - (state.HP or 0))
end

function PlayerTarget:HealFromStatus(_, p: number, _): number
	if not isServer then
		return 0
	end
	local state = self._state
	local hp = state.HP or 0
	state:Heal(p)
	return math.max(0, (state.HP or 0) - hp)
end

local function cache(p, value) -- 2 equivalent calls inferred from this helper
	rawset(p, "__statusTarget", value)
	return value
end

function Target.forNPC(npc)
	local v = rawget(npc, "__statusTarget")
	if not v then
		v = NpcTarget.new(npc)
		cache(npc, v) -- inferred equivalent call
	end

	return v
end

function Target.forPlayerState(state)
	local v = rawget(state, "__statusTarget")
	if not v then
		v = PlayerTarget.new(state)
		cache(state, v) -- inferred equivalent call
	end

	return v
end

function Target.fromEntity(p)
	if type(p) ~= "table" then
		return nil
	end
	local result = rawget(p, "__statusTarget")
	if result then
		return result
	end
	if rawget(p, "Player") ~= nil and rawget(p, "Properties") ~= nil then
		return Target.forPlayerState(p)
	end

	if rawget(p, "UID") ~= nil and rawget(p, "Died") ~= nil then
		return Target.forNPC(p)
	end
	return nil
end

function Target.fromDescriptor(kind: string, instance, object)
	if kind == "Player" then
		local v = if typeof(instance) == "Instance" then instance else Players:GetPlayerByUserId(instance)
		if not v then
			return nil
		end

		return v
	elseif kind == "NPC" then
		return object and object:GetNPC(instance)
	end
	return nil
end

Target.NpcTarget = NpcTarget
Target.PlayerTarget = PlayerTarget

return Target