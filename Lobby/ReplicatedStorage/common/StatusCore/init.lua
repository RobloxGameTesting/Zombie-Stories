local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local isServer = RunService:IsServer()

local BaseStatus = require(script.Classes.BaseStatus)
local DamageOverTimeStatus = require(script.Classes.DamageOverTimeStatus)
local MovementModifierStatus = require(script.Classes.MovementModifierStatus)
local StagedStatus = require(script.Classes.StagedStatus)
local StackMode = require(script.Runtime.StackMode)
local Types = require(script.Types)
local StatusContainer = require(script.Runtime.StatusContainer)
local Target = require(script.Runtime.Target)
local NPCRegistry = require(game.ReplicatedStorage.common.NPCRegistry)
local StatusCoreEvent = require(game.ReplicatedStorage.common.RedEvents.Framework.StatusCoreEvent)

local function now(): number
	return workspace:GetServerTimeNow()
end

local registry = {}
local dict = {}

function registry.get(name: string)
	return dict[name]
end

local StatusCore = {}

function StatusCore.register(name: string, result)
	if dict[name] and dict[name] ~= result then
		warn(("[StatusCore] effect %q registered twice"):format(name))
	end
	dict[name] = result
end

local function isEffectClass(instance): boolean -- 1 equivalent call inferred from this helper
	return type(instance) == "table" and type(instance.extend) == "function" and instance.ClassName ~= nil
end

function StatusCore.registerFolder(effects)
	if not effects then
		return
	end
	for _, moduleScript in effects:GetChildren() do
		if moduleScript:IsA("ModuleScript") then
			local success, result = pcall(require, moduleScript)
			if not success then
				warn(("[StatusCore] failed to load effect %q: %s"):format(moduleScript.Name, tostring(result)))
			elseif isEffectClass(result) then -- inferred equivalent call
				StatusCore.register(moduleScript.Name, result)
				StatusCore.registerFolder(moduleScript)
			end
		end
	end
end

local object = setmetatable({}, { __mode = "k" })

local function replicate(op, name: string, object, object2)
	if not isServer then
		return
	end
	StatusCoreEvent:FireAllClients({
		kind = object2:GetKind(),
		id = object2:GetId(),
		op = op,
		name = name,
		data = object and object:Serialize() or nil,
	})
end

local function makeCtx() -- 1 equivalent call inferred from this helper
	return {
		isServer = isServer,
		now = now,
		registry = registry,
		replicate = if isServer then replicate else nil,
	}
end

function StatusCore.containerFor(p)
	if not p then
		return nil
	end
	local result = rawget(p, "__statusContainer")
	if result then
		return result
	end

	local target = Target.fromEntity(p)
	if not target then
		warn("[StatusCore] containerFor: entity is neither a PlayerState nor an NPC object")
		return nil
	end

	local statusContainer = StatusContainer.new(target, makeCtx()) -- inferred equivalent call
	rawset(p, "__statusContainer", statusContainer)
	object[statusContainer] = true
	return statusContainer
end

function StatusCore.destroyContainer(p)
	local instance = p and rawget(p, "__statusContainer")
	if instance then
		object[instance] = nil
		instance:Destroy()
		rawset(p, "__statusContainer", nil)
	end
end

function StatusCore.apply(p, p2)
	local containerFor = StatusCore.containerFor(p)
	return containerFor and containerFor:Apply(p2)
end

function StatusCore.applyProc(source, p, p2)
	local clone = table.clone(p2)
	if clone.Source == nil then
		clone.Source = source
	end
	return StatusCore.apply(p, clone)
end

function StatusCore.remove(path, p: string)
	local v = path and rawget(path, "__statusContainer")
	if v then
		v:Remove(p)
	end
end

function StatusCore.clear(p)
	local v = p and rawget(p, "__statusContainer")
	if v then
		v:Clear()
	end
end

function StatusCore.get(p, p2: string)
	local v = p and rawget(p, "__statusContainer")
	return v and v:Get(p2)
end

function StatusCore.has(p, p2: string)
	local v = p and rawget(p, "__statusContainer")
	return v ~= nil and v:Has(p2)
end

function StatusCore.getPotency(p, p2: string)
	local v = p and rawget(p, "__statusContainer")
	return v and v:GetPotency(p2) or 0
end

function StatusCore.addPotency(p, p2: string, p3: number)
	local v = p and rawget(p, "__statusContainer")
	if v then
		v:AddPotency(p2, p3)
	end
end

function StatusCore.snapshot(p, p2)
	local v = p and rawget(p, "__statusContainer")
	return if v then v:Snapshot(p2) else {}
end

function StatusCore.restore(p, p2, p3)
	local v = p and rawget(p, "__statusContainer")
	if v then
		v:RestoreFrom(p2, p3)
	end
end

function StatusCore.setPaused(p, paused: boolean)
	local v = p and rawget(p, "__statusContainer")
	if v then
		v:SetPaused(paused)
	end
end

function StatusCore.getEffectClass(key: string)
	return dict[key]
end

function StatusCore.hasFamily(p, p2: string)
	local v = p and rawget(p, "__statusContainer")
	return v ~= nil and v:HasFamily(p2)
end

function StatusCore.getFamily(p, p2: string)
	local v = p and rawget(p, "__statusContainer")
	return v and v:GetFamily(p2) or {}
end

function StatusCore.getFamilyPotency(p, p2: string)
	local v = p and rawget(p, "__statusContainer")
	return v and v:GetFamilyPotency(p2) or 0
end

StatusCore.Tags = table.freeze({ Ailment = "Ailment" })

function StatusCore.getByTag(p, tag: string)
	local v = p and rawget(p, "__statusContainer")
	return v and v:GetByTag(tag) or {}
end

function StatusCore.getWeaponMult(p, p2, key: string)
	local passiveModifiers = p2 and p2.PassiveModifiers
	local passiveModifier = passiveModifiers and passiveModifiers[key] or 1
	local statusModifiers = p2 and p2.StatusModifiers
	local v = statusModifiers and p and rawget(p, "__statusContainer")
	if not v or not statusModifiers then
		return passiveModifier
	end
	for k, statusModifier in statusModifiers do
		local fn = statusModifier[key]
		if fn and v:Has(k) then
			passiveModifier *= if type(fn) == "function" then fn(v:GetPotency(k), p) else fn
		end
	end
	return passiveModifier
end

function StatusCore.getWeaponBonus(p, p2, key: string)
	local v = p and rawget(p, "__statusContainer")
	if not v then
		return 0
	end
	local sum = 0
	local statusModifiers = p2 and p2.StatusModifiers
	for k, effect in v:GetEffectMap() do
		local weaponBonuses = effect.WeaponBonuses
		sum += weaponBonuses and weaponBonuses[key] or 0
		local statusModifier = statusModifiers and statusModifiers[k]
		local fn = statusModifier and statusModifier[key]
		if fn then
			sum += if type(fn) == "function" then fn(effect.Potency, p) else fn
		end
	end
	return sum
end

function StatusCore.getStatMult(p, key: string)
	local v = p and rawget(p, "__statusContainer")
	if not v or v:IsEmpty() then
		return 1
	end
	local v2 = 1
	for _, v3 in v:GetAll() do
		local statModifiers = v3.StatModifiers
		local statModifier = statModifiers and statModifiers[key]
		if statModifier then
			v2 *= if type(statModifier) == "function" then statModifier(v3) else statModifier
		end
	end
	return v2
end

function StatusCore.notifyHealed(p, p2: number, p3)
	local v = p and rawget(p, "__statusContainer")
	if not v or v:IsEmpty() or not (p2 > 0) then
		return
	end

	local list
	for _, v2 in v:GetAll() do
		if v2.OnHealed then
			list = list or {}
			table.insert(list, v2)
		end
	end
	if list then
		for _, item in list do
			if not item._destroyed then
				item:OnHealed(p2, p3)
			end
		end
	end
end

function StatusCore.notifyDamageDealt(p, amount: number, p2)
	local v = p and rawget(p, "__statusContainer")
	if not v or v:IsEmpty() or not (amount > 0) then
		return
	end

	local list
	for _, v2 in v:GetAll() do
		if v2.OnDamageDealt then
			list = list or {}
			table.insert(list, v2)
		end
	end
	if list then
		for _, item in list do
			if not item._destroyed then
				item:OnDamageDealt(amount, p2)
			end
		end
	end
end

local currentPlayerStateResolver
function StatusCore.setPlayerStateResolver(playerStateResolver)
	currentPlayerStateResolver = playerStateResolver
end

local skillTree = script.Parent:FindFirstChild("skillTree")
local playerStats = skillTree and skillTree:FindFirstChild("PlayerStats")
if playerStats then
	require(playerStats).registerSource("Status", function(p, p2: string, p3: number)
		local v = currentPlayerStateResolver and currentPlayerStateResolver(p)
		return p3 * StatusCore.getStatMult(v, p2)
	end)
end

local function resolveContainerFromPacket(kind: string, instance)
	if kind == "NPC" then
		local npc = NPCRegistry:GetNPC(instance)
		return npc and StatusCore.containerFor(npc)
	elseif kind == "Player" then
		local v = if typeof(instance) == "Instance" then instance else Players:GetPlayerByUserId(instance)
		if not v or not currentPlayerStateResolver then
			return nil
		end
		local result = currentPlayerStateResolver(v)
		return result and StatusCore.containerFor(result)
	end
	return nil
end

if isServer then
	StatusCoreEvent:SetServerListener(function(player, p)
		if type(p) ~= "table" or not p.resync then
			return
		end
		for k in object do
			local target = k._target
			for name, v in k:GetAll() do
				StatusCoreEvent:FireClient(player, {
					kind = target:GetKind(),
					id = target:GetId(),
					op = "Apply",
					name = name,
					data = v:Serialize(),
				})
			end
		end
	end)
else
	local ReplicationQueue = require(script.Runtime.ReplicationQueue)
	local replicationQueue = ReplicationQueue.new(resolveContainerFromPacket, now)

	local function showStatusDamage(damage)
		local DamageIndicator_Util = require(game.ReplicatedStorage.common.NPCs_Shared.Utils.DamageIndicator_Util)
		DamageIndicator_Util.Init()
		for _, item in damage do
			local npc = NPCRegistry:GetNPC(item.id)
			local target = npc and Target.fromEntity(npc)
			local attachment = target and target:GetAttachment()
			if attachment then
				local result = registry.get(item.name)
				DamageIndicator_Util.Display(attachment, item.amount, {
					Color = result and result.Color,
					Icon = result and result.Icon,
				})
			end
		end
	end

	StatusCoreEvent:SetClientListener(function(p)
		if type(p) == "table" and p.damage then
			showStatusDamage(p.damage)
			return
		end
		replicationQueue:Push(p)
	end)

	task.spawn(function()
		while true do
			task.wait(0.2)
			replicationQueue:Flush()
		end
	end)

	StatusCoreEvent:FireServer({ resync = true })
end

RunService.Heartbeat:Connect(function(dt: number)
	for k in object do
		local success, result = pcall(k.Update, k, dt)
		if not success then
			warn("[StatusCore] container update error: " .. tostring(result))
		end
	end
end)

StatusCore.registerFolder(script:FindFirstChild("Effects"))

StatusCore.BaseStatus = BaseStatus
StatusCore.DamageOverTimeStatus = DamageOverTimeStatus
StatusCore.MovementModifierStatus = MovementModifierStatus
StatusCore.StagedStatus = StagedStatus
StatusCore.SharedPool = require(script.Runtime.SharedPool)
StatusCore.StackMode = StackMode
StatusCore.Target = Target

return StatusCore