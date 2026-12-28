local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DamageFalloffUtil = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/DamageFalloffUtil")

local WeaponMods = {}

local keys = {
	"RecoilMult",
	"SpreadMult",
	"ReloadTimeMult",
	"ReloadPartialMult",
	"ReloadEmptyMult",
	"StaminaCostMult",
}
local set = { PelletsAdded = true, PierceAdd = true }

local items = { "DelayPerShot", "HeavyDelayPerShot", "FireRate", "HipFireRate", "ADSFireRate" }
local items2 = { "Damage", "AimDmg", "HipDmg" }
local list = { "BulletsPerShot", "ADSPellets", "HipFirePellets" }
local items3 = { "SwingAnimationTimeScale", "HeavySwingAnimationTimeScale" }

local items4 = { "SwingStart", "SwingEnd", "HeavySwingStart", "HeavySwingEnd" }
local items5 = { "start", "delaytime" }

local dict = {}
local object = setmetatable({}, { __mode = "k" })
local done = false
local flag = false

local function decode(value)
	if type(value) ~= "string" or value == "" then
		return {}
	end
	local v = dict[value]
	if v == nil then
		local success, result = pcall(HttpService.JSONDecode, HttpService, value)
		v = if success and type(result) == "table" then result else {}
		dict[value] = v
	end
	return v
end

local function getMult(passiveModifiers, key: string): number -- 4 equivalent calls inferred from this helper
	local passiveModifier = passiveModifiers[key]
	return if type(passiveModifier) == "number" then math.max(passiveModifier, 0.01) else 1
end

local function swapMult(dict, items, mult: number, mult2: number, p: number?)
	if mult == mult2 or not dict then
		return
	end
	for _, item in items do
		local v = dict[item]
		if v == nil then
			v = p
		end
		if type(v) == "number" then
			dict[item] = math.round(v / mult * mult2 / 1e-6) * 1e-6
		end
	end
end

local function swapSwingSpeed(config, swingAnimationMult: number, mult: number)
	if swingAnimationMult == mult then
		return
	end
	swapMult(config, items3, swingAnimationMult, mult, 1)
	swapMult(config, items4, mult, swingAnimationMult)

	local set = {}
	local function scale(key) -- 2 equivalent calls inferred from this helper
		if type(key) ~= "table" or set[key] then
			return
		end
		set[key] = true
		swapMult(key, items5, mult, swingAnimationMult)
	end
	for _, v in if type(config.SwingData) == "table" then config.SwingData else {} do
		scale(v) -- inferred equivalent call

		for _, v2 in if type(v) == "table" and type(v.multi_data) == "table" then v.multi_data else {} do
			scale(v2) -- inferred equivalent call
		end
	end
end

local function mergeStats(passiveModifiers, items)
	for k, item in items do
		if type(item) ~= "number" then
			continue
		end
		local passiveModifier = passiveModifiers[k]
		if set[k] then
			passiveModifiers[k] = (passiveModifier or 0) + item
		elseif k == "PierceReductionFloor" then
			passiveModifiers[k] = math.max(passiveModifier or 0, item)
		else
			passiveModifiers[k] = (passiveModifier or 1) * item
		end
	end
end

local function categoryOf(weaponId) -- 1 equivalent call inferred from this helper
	local decoded = decode(ReplicatedStorage:GetAttribute("WeaponCategories"))
	return decoded[tostring(weaponId)]
end

function WeaponMods.SetCategories(value)
	ReplicatedStorage:SetAttribute("WeaponCategories", HttpService:JSONEncode(value))
end

function WeaponMods.Set(instance, value)
	instance:SetAttribute("WeaponMods", if next(value) then HttpService:JSONEncode(value) else nil)
end

function WeaponMods.SetAll(instance, key: string, items, only)
	local clone = table.clone(decode(instance:GetAttribute("WeaponModsAll")))
	if items and next(items) then
		local clone2 = table.clone(items)
		clone2.Only = only
		clone[key] = clone2
	else
		clone[key] = nil
	end
	instance:SetAttribute("WeaponModsAll", if next(clone) then HttpService:JSONEncode(clone) else nil)
end

function WeaponMods.GetBase(p, key: string)
	local entry = p[key]
	local appliedMods = p.AppliedMods
	if type(entry) == "number" and appliedMods and table.find(list, key) then
		return entry - (appliedMods.PelletsAdded or 0)
	end
	return entry
end

function WeaponMods.Apply(config, weaponId, localPlayer)
	if type(config) ~= "table" or not localPlayer then
		return
	end
	local category = categoryOf(weaponId) -- inferred equivalent call
	local v = if category then decode(localPlayer:GetAttribute("WeaponMods"))[category] else nil
	local decoded = decode(localPlayer:GetAttribute("WeaponModsAll"))
	local appliedMods = config.AppliedMods
	if not v and not next(decoded) and not appliedMods then
		return
	end
	local appliedMods2 = appliedMods or {}
	local passiveModifiers = {}
	mergeStats(passiveModifiers, v or {})
	for _, items6 in decoded do
		if type(items6.Only) ~= "table" or category and table.find(items6.Only, category) then
			mergeStats(passiveModifiers, items6)
		end
	end
	if config.IsMelee then
		mergeStats(passiveModifiers, {
			DamageMult = passiveModifiers.MeleeDamageMult,
			StaminaCostMult = passiveModifiers.MeleeStaminaCostMult,
		})
	end
	local mult = getMult(passiveModifiers, "DelayPerShotMult") -- inferred equivalent call
	swapMult(config, items, appliedMods2.DelayPerShotMult or 1, mult)
	local mult2 = getMult(passiveModifiers, "HeadMultiplierMult") -- inferred equivalent call
	swapMult(config.Multipliers, { "Head" }, appliedMods2.HeadMultiplierMult or 1, mult2)
	local mult3 = getMult(passiveModifiers, "DamageMult") -- inferred equivalent call
	local damageMult = appliedMods2.DamageMult or 1
	swapMult(config, items2, damageMult, mult3)
	if damageMult ~= mult3 and config.DamageDropoff then
		config.DamageDropoff = DamageFalloffUtil.RescaleDropoff(config.DamageDropoff, damageMult, mult3)
	end
	local mult4 = getMult(passiveModifiers, "SwingAnimationMult") -- inferred equivalent call
	if config.IsMelee then
		swapSwingSpeed(config, appliedMods2.SwingAnimationMult or 1, mult4)
	end

	local pelletsAdded = if type(passiveModifiers.PelletsAdded) == "number" then passiveModifiers.PelletsAdded else 0
	local appliedModsPelletsAdded = appliedMods2.PelletsAdded or 0
	if pelletsAdded ~= appliedModsPelletsAdded then
		for _, item in list do
			if type(config[item]) == "number" then
				config[item] += pelletsAdded - appliedModsPelletsAdded
			end
		end
	end

	local pierceAdd = passiveModifiers.PierceAdd or 0
	if type(config.Penetration) == "number" or pierceAdd ~= 0 then
		config.Penetration = (config.Penetration or 0) + pierceAdd - (appliedMods2.PierceAdd or 0)
	end

	local pierceReductionFloor = passiveModifiers.PierceReductionFloor
	local ownPierceReduction = appliedMods2.OwnPierceReduction
	if pierceReductionFloor then
		ownPierceReduction = ownPierceReduction or config.PenetrationReduction or 0.5

		if ownPierceReduction < 0 then
			config.PenetrationReduction = ownPierceReduction
		else
			config.PenetrationReduction = math.max(ownPierceReduction, pierceReductionFloor)
		end
	elseif ownPierceReduction then
		config.PenetrationReduction = ownPierceReduction
		ownPierceReduction = nil
	end

	local passiveModifiers2
	for _, key in keys do
		local passiveModifier = passiveModifiers[key]
		if type(passiveModifier) == "number" and passiveModifier ~= 1 then
			passiveModifiers2 = passiveModifiers2 or {}
			passiveModifiers2[key] = passiveModifier
		end
	end
	config.PassiveModifiers = passiveModifiers2

	config.AppliedMods = {
		DelayPerShotMult = mult,
		HeadMultiplierMult = mult2,
		DamageMult = mult3,
		SwingAnimationMult = mult4,
		PelletsAdded = pelletsAdded,
		PierceAdd = pierceAdd,
		OwnPierceReduction = ownPierceReduction,
	}
end

function WeaponMods.Track(p)
	local localPlayer = Players.LocalPlayer
	if not localPlayer or RunService:IsServer() then
		return
	end
	object[p] = true
	WeaponMods.Apply(p.Config, p.WeaponId, localPlayer)

	if done then
		return
	end
	done = true
	local function reapply()
		local flag2 = false

		for k in object do
			if k.Meleeing then
				flag2 = true
			else
				WeaponMods.Apply(k.Config, k.WeaponId, localPlayer)
			end
		end
		if flag2 and not flag then
			flag = true
			task.delay(0.5, function()
				flag = false
				reapply()
			end)
		end
	end
	localPlayer:GetAttributeChangedSignal("WeaponMods"):Connect(reapply)
	localPlayer:GetAttributeChangedSignal("WeaponModsAll"):Connect(reapply)
	ReplicatedStorage:GetAttributeChangedSignal("WeaponCategories"):Connect(reapply)
end

return WeaponMods