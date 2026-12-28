local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponStats = {}
local v

local dict = {
	DAMAGE = 260,
	RPM = 900,
	RANGE = 1600,
	PENETRATION = 8,
	HEADSHOT = 3,
	MOBILITY = 2,
	CONTROL = 1,
	HANDLING = 1,
	AMMO = 120,
	RESERVE = 600,
}

local config = {
	RANGE = { "Range", "MaxRange", "BulletRange", "RayRange", "Distance" },
	HANDLING = { "Handling", "ReloadSpeed", "EquipSpeed", "ADSSpeed" },
}

local function numberOr(p, p2: number): number? -- 9 equivalent calls inferred from this helper
	local number = tonumber(p)
	return if number ~= nil then number else p2
end

local function firstNumber(weaponConfig, list, p: number): number? -- 2 equivalent calls inferred from this helper
	for _, item in ipairs(list) do
		local number = tonumber(weaponConfig[item])
		if number ~= nil then
			return number
		end
	end
	return p
end

function WeaponStats.normalize(p: number, key: string): number
	local v = dict[key] or 1
	if v <= 0 then
		return 0
	end
	return math.clamp((tonumber(p) or 0) / v, 0, 1)
end

local function inverseNormalize(p: number, p2: number): number -- 6 equivalent calls inferred from this helper
	local number = tonumber(p)
	if not number or number <= 0 then
		return 0.5
	end
	return math.clamp(1 - number / p2, 0, 1)
end

local function stat(label: string, value: string, value2: number) -- 10 equivalent calls inferred from this helper
	return {
		Label = label,
		Value = value,
		Alpha = math.clamp(value2 or 0, 0, 1),
	}
end

function WeaponStats.extract(id)
	v = v or require(ReplicatedStorage.common.WepConfig)
	local weaponConfig = v:GetWeaponConfig(id)
	if not weaponConfig then
		return nil
	end
	local result = numberOr(weaponConfig.DelayPerShot, 0) -- inferred equivalent call
	local v2 = if result > 0 then math.floor(60 / result) else 0
	local result2 = numberOr(weaponConfig.ShotgunPellets, if weaponConfig.IsShotgun then 10 else 1) -- inferred equivalent call
	local result3 = numberOr(weaponConfig.Damage, 0) -- inferred equivalent call
	local product = result3 * math.max(1, result2)
	local result4 = numberOr(weaponConfig.Ammo, 0) -- inferred equivalent call
	local result5 = numberOr(weaponConfig.StoredAmmo, 0) -- inferred equivalent call
	local result6 = numberOr(weaponConfig.HeadshotMultiplier, 1) -- inferred equivalent call
	local result7 = numberOr(weaponConfig.Penetration, 0) -- inferred equivalent call
	local firstNumber2 = firstNumber(weaponConfig, config.RANGE, 700) -- inferred equivalent call
	local result8 = numberOr(weaponConfig.EquippedWalkspeedMultiplier, 1) -- inferred equivalent call
	local result9 = numberOr(weaponConfig.HolsteredWalkspeedMultiplier, 1) -- inferred equivalent call
	local text = ('%.2fx <font color="#f2b035">(%.2fx)</font>'):format(result8, result9)

	local verticalRecoil = tonumber(weaponConfig.VerticalRecoil)
	local horizontalRecoil = tonumber(weaponConfig.HorizontalRecoil)
	local spread = tonumber(weaponConfig.Spread) or tonumber(weaponConfig.HipSpread) or tonumber(weaponConfig.Bloom)
	local v3 = 0.55
	if verticalRecoil or horizontalRecoil then
		v3 = inverseNormalize((verticalRecoil or 0) + (horizontalRecoil or 0), 12) -- inferred equivalent call
	elseif spread then
		v3 = inverseNormalize(spread, 8) -- inferred equivalent call
	elseif tonumber(weaponConfig.Control) then
		v3 = WeaponStats.normalize(weaponConfig.Control, "CONTROL")
	end

	local value = firstNumber(weaponConfig, config.HANDLING, 0.55) -- inferred equivalent call
	if tonumber(weaponConfig.ReloadTime) then
		value = inverseNormalize(weaponConfig.ReloadTime, 5) -- inferred equivalent call
	elseif tonumber(weaponConfig.EquipTime) then
		value = inverseNormalize(weaponConfig.EquipTime, 2) -- inferred equivalent call
	elseif value > 1 then
		value = inverseNormalize(value, 5) -- inferred equivalent call
	end

	local text2 = tostring(result3)
	if weaponConfig.IsShotgun then
		text2 = ("%s x%d"):format(tostring(result3), result2)
	end

	local label = weaponConfig.IsMelee and "DELAY" or "RPM"
	local text3 = if weaponConfig.IsMelee then string.format("%.2fs", result) else tostring(v2)
	local label2 = weaponConfig.IsMelee and "CAN STUN" or "AMMO"
	local value2 = if weaponConfig.IsMelee then weaponConfig.CanStunEnemies and "YES" or "NO" else tostring(result4)
	local value3 = weaponConfig.IsMelee and "--" or tostring(result5)

	return {
		Id = id,
		Config = weaponConfig,
		IsMelee = weaponConfig.IsMelee == true,
		Summary = ("DMG %s  %s %s"):format(text2, label, text3),
		Combat = {
			stat("DAMAGE", text2, WeaponStats.normalize(product, "DAMAGE")), -- inferred equivalent call
			stat( -- inferred equivalent call
				label,
				text3,
				if weaponConfig.IsMelee then inverseNormalize(result, 2) else WeaponStats.normalize(v2, "RPM") -- inferred equivalent call
			),
			stat("RANGE", tostring(math.floor(firstNumber2)), WeaponStats.normalize(firstNumber2, "RANGE")), -- inferred equivalent call
			stat("PENETRATION", tostring(result7), WeaponStats.normalize(result7, "PENETRATION")), -- inferred equivalent call
			stat("HEADSHOT", tostring(result6) .. "x", WeaponStats.normalize(result6, "HEADSHOT")), -- inferred equivalent call
		},
		Stats = {
			stat("MOBILITY", text, WeaponStats.normalize(result8, "MOBILITY")), -- inferred equivalent call
			stat("CONTROL", tostring(math.floor(v3 * 100)), v3), -- inferred equivalent call
			stat("HANDLING", tostring(math.floor(math.clamp(value, 0, 1) * 100)), math.clamp(value, 0, 1)), -- inferred equivalent call
			stat( -- inferred equivalent call
				label2,
				value2,
				if weaponConfig.IsMelee then (if weaponConfig.CanStunEnemies then 1 else 0.2) else WeaponStats.normalize(result4, "AMMO")
			),
			stat("RESERVE", value3, WeaponStats.normalize(result5, "RESERVE")), -- inferred equivalent call
		},
	}
end

return WeaponStats