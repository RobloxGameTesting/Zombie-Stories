local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local isClient = RunService:IsClient()
local isServer = RunService:IsServer()

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)
local DamageFalloffUtil = require(ReplicatedStorage.common.NPCs_Shared.Utils.DamageFalloffUtil)

local SkillDamageUtil = require(ReplicatedStorage.common.NPCs_Shared.Utils.SkillDamageUtil)

local byName = {}

local function calcDamageDropoff(startPos, instance, config, p) -- 2 equivalent calls inferred from this helper
	if not config.DamageDropoff then
		return config.Damage
	end
	local position = instance.Position
	local lastValue = (startPos - position).Magnitude

	if p and (isClient or math.abs(p - lastValue) <= 0.01) then
		lastValue = p
	end
	return DamageFalloffUtil.CalculateDamageAtDistance(config, lastValue)
end

local function calcArmorDamage(p, config, p2, startPos, instance, p3) -- 1 equivalent call inferred from this helper
	local lvl = p.Lvl
	local _hp = p.HP

	local v = (config.UsesHP and 0.25 or config.ArmorDamageReduction or 0.5) ^ math.max(lvl - p2, 1)
	return calcDamageDropoff(startPos, instance, config, p3) * v -- inferred equivalent call
end

return function(object, data, key: string?, p: number?)
	if object._Destroyed or table.isfrozen(object) then
		return
	end

	local startPos = data.startPos
	local raycastResult = data.raycastResult
	local weapon = data.weapon
	local prevHit = data.prevHit
	local ignoreList = data.ignoreList or {}
	local toNetwork = data.toNetwork or {}
	local hitContext = weapon.Config.HitContext
	local roundedDistance = data.roundedDistance or hitContext and hitContext.RoundedDistance
	local v = roundedDistance and tonumber(roundedDistance)
	local shooter = SkillDamageUtil.GetShooter(data.shooter)

	local instance, flag

	if key then
		if not object.Model or not object.Model.Parent then
			return
		end

		if object.ArmorHPs and object.ArmorHPs[key] then
			local armorHP = object.ArmorHPs[key]

			instance = object.Model[armorHP[2]]
			flag = true
		elseif object.UIDTable and object.UIDTable[key] then
			instance = object.UIDTable[key]
		end
	else
		instance = raycastResult.Instance
		key = instance:GetAttribute("uid")
	end

	if instance and key then
		local flag2 = false

		local config = weapon.Config

		local v2 = {}

		local v3 = 1

		if GameState.Data.Variables.HeadshotOnly and not object.IgnoreHeadshotOnly then
			local name = object.Model.Name
			if not byName[name] then
				byName[name] = {
					HasHead = object.Model:FindFirstChild("Head"),
				}
			end

			if byName[name].HasHead then
				v3 = 0
			end
		end

		local v4 = if flag then 1 else v3
		local multipliers = config.Multipliers or {}

		if not flag then
			if
				string.find(instance.Name, "Arm")
				or string.find(instance.Name, "Torso")
				or string.find(instance.Name, "Leg")
			then
				v4 = v3 * 1
			elseif string.find(instance.Name, "Head") and not object.NoHeadshot then
				if object.HeadshotBlocked then
					v4 = v3
				else
					v4 = multipliers.Head or 1
					v2.HitHeadshot = true
				end
			end
		end

		local hitMultiplier = object.HitMultipliers and object.HitMultipliers[key]
		if hitMultiplier ~= nil then
			v4 = hitMultiplier
			v2.HitHeadshot = nil
		end

		local versusMult = data.versusMult or 1
		local v5 = calcDamageDropoff(startPos, instance, config, v) * v4 * versusMult -- inferred equivalent call

		local resistances = object.Resistances

		if config.DamageCalculation then
			v5 = config.DamageCalculation(weapon, v5, object, v4) or v5
		end
		if resistances then
			if config.IsMelee and resistances.Melee then
				v5 *= resistances.Melee
			elseif not config.IsMelee and resistances.Bullet then
				v5 *= resistances.Bullet
			end
		end

		local penetrationReduction = config.PenetrationReduction or 0.5
		local len = #prevHit

		if len >= 1 then
			local v6 = 1 * penetrationReduction ^ len
			v5 *= v6
		end

		local penetration = config.Penetration or 0
		local difference = penetration - len

		local uid = object.UID
		if weapon.lastZombieHit ~= uid then
			weapon.lastZombieHit = uid
			table.insert(toNetwork, uid)
		end

		if object.ArmorHPs and object.ArmorHPs[key] then
			local entry = object.ArmorHPs.HPDir[object.ArmorHPs[key][1]]

			local lvl = entry.Lvl
			local hp = entry.HP

			if object.ArmorShot then
				object:ArmorShot(data)
			end
			flag2 = true
			local armorDamage = calcArmorDamage(entry, config, difference, startPos, instance, v) -- inferred equivalent call
			armorDamage *= config.ArmorDamageMultiplier or 1

			armorDamage *= shooter and shooter:GetAttribute("Skill_DamageMult") or 1
			armorDamage *= SkillDamageUtil.GetStatusMultiplier(shooter)

			local armorResistances = object.ArmorResistances
			if armorResistances then
				if config.IsMelee and armorResistances.Melee then
					armorDamage *= armorResistances.Melee
				elseif not config.IsMelee and armorResistances.Bullet then
					armorDamage *= armorResistances.Bullet
				end
			end

			local hp2 = math.max(0, hp - armorDamage)
			entry.HP = hp2

			v2.ArmorDamage = hp - hp2

			if hp2 <= 0 then
				if object.ArmorBroken then
					object:ArmorBroken(instance.Parent)
					v2.BrokeArmor = true
				end
				for _, part in instance.Parent:GetChildren() do
					if part:IsA("BasePart") then
						part.CanQuery = false
					end
				end
			end

			if entry.Wall then
				v2.HitWall = true
				v2.WallBlocked = difference < lvl
			else
				v2.HitArmor = true
			end

			local v6 = v5
			if isClient then
				v6 += 0.01
			end
			local text = string.format("%.2f", v6)

			if isClient then
				table.insert(toNetwork, "h" .. key .. "_" .. text)
			end
		elseif object.UIDTable and object.UIDTable[key] then
			local v6 = tonumber(string.format("%.2f", v5))
			if isServer and p and p > v6 and p <= v6 * 1.25 then
				v6 = p
			end
			local v7 = v6
			local multiplier, v8 = SkillDamageUtil.GetMultiplier(shooter, v2.HitHeadshot)
			v6 *= multiplier

			if object.FleshShot then
				object:FleshShot(data, v6)
			end
			flag2 = true
			if isServer then
				if v8 and v8.IsDowned then
					v8:AddSecondWindDamage(v6)
				end
				if shooter and object.ReconcileDamage then
					object.ReconcileDamage(shooter, v6, key, hitContext and hitContext.PredictionId)
				end
				object:ChangeHealth(-v6)
			else
				object:ClientChangeHealth(-v6)
			end

			local text = key .. "_" .. string.format("%.2f", v7)
			if isClient and data.PredictionId then
				text ..= "_" .. tostring(data.PredictionId)
			end
			if object.HP <= 0 then
				table.insert(toNetwork, "k" .. text)
				v2.Killed = true
			else
				table.insert(toNetwork, "h" .. text)
			end

			v2.BloodNPC = { config, object.UID, key }
		end

		if flag2 then
			table.insert(prevHit, instance.Parent)
			table.insert(ignoreList, instance.Parent)
		end

		if object.Shot then
			object:Shot(data)
		end

		object.Model:SetAttribute("HP", object.HP)

		return v2
	end
end