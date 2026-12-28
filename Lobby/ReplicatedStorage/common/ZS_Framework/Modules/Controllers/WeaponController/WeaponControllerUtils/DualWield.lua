local DualWield = {}

local debounce = false
local leftWeapon
local currentWeapon
local kind = "Right"
local reloading = false
local reloading2 = false

local lpc
local inventory
local currentWeaponGetter
local currentWeaponSetter
local weaponEquippedSignal
local ammoChangedSignal
local quickSwapModule

local ViewmodelManager
local FakeArmUtil
local ArmModelUtil
local PlayerHandler
local Weapon

local function lazyLoad()
	if ViewmodelManager then return end

	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local parent = script.Parent.Parent.Parent
	local classes = parent.Parent:WaitForChild("Classes")

	ViewmodelManager = require(parent.ViewmodelManager)
	FakeArmUtil = require(classes.Viewmodel.ViewmodelUtils.FakeArmUtil)
	ArmModelUtil = require(classes.Viewmodel.ViewmodelUtils.ArmModelUtil)
	PlayerHandler = require(ReplicatedStorage.common:WaitForChild("PlayerHandler"))
	Weapon = require(classes.Weapon)
end

function DualWield:Init(data)
	lpc = data.LPC
	inventory = data.Inventory
	currentWeaponGetter = data.CurrentWeaponGetter
	currentWeaponSetter = data.CurrentWeaponSetter
	weaponEquippedSignal = data.WeaponEquippedSignal
	ammoChangedSignal = data.AmmoChangedSignal
	quickSwapModule = data.QuickSwapModule
end

function DualWield:IsActive()
	return debounce
end

function DualWield:GetWeapons()
	if not debounce then
		return nil, nil
	end
	return currentWeapon, leftWeapon
end

function DualWield:GetRightWeapon()
	return currentWeapon
end

function DualWield:GetLeftWeapon()
	return leftWeapon
end

function DualWield:IsRightReloading()
	return reloading
end

function DualWield:IsLeftReloading()
	return reloading2
end

function DualWield:GetActiveWeapons()
	local activeWeapons = {}
	if debounce then
		if currentWeapon then table.insert(activeWeapons, currentWeapon) end
		if leftWeapon then table.insert(activeWeapons, leftWeapon) end
	elseif currentWeaponGetter() then
		table.insert(activeWeapons, currentWeaponGetter())
	end
	return activeWeapons
end

function DualWield:Start(key): boolean
	if debounce then
		return false
	end

	lazyLoad()

	local entry = inventory[key]
	if not entry then
		return false
	end

	if not entry.Config.CanDualWield then
		return false
	end

	if entry.Config.IsMelee then
		return false
	end

	if quickSwapModule and quickSwapModule:IsActive() then
		quickSwapModule:Cancel()
	end

	local currentWeaponGetter2 = currentWeaponGetter()
	if currentWeaponGetter2 and currentWeaponGetter2 ~= entry then
		ViewmodelManager:Unequip(currentWeaponGetter2)
		currentWeaponGetter2:ForceUnequip()
	end

	local weapon = Weapon.new(entry.WeaponId, entry.Mods and entry.Mods:Serialize())
	if not weapon then
		warn("[DualWield] Failed to create left weapon for dual wield")
		return false
	end

	weapon.Slot = entry.Slot
	weapon.Ammo = entry.Ammo
	weapon.StoredAmmo = entry.StoredAmmo

	debounce = true
	kind = "Right"
	reloading = entry.Reloading or false
	reloading2 = false
	currentWeapon = entry
	leftWeapon = weapon

	currentWeapon.IsDualWieldRight = true
	if currentWeapon.Viewmodel then
		currentWeapon.Viewmodel.ForceOneHanded = true
		currentWeapon.Viewmodel.RightArmOnly = true
		currentWeapon.Viewmodel.UseArmModels = true
		currentWeapon.Viewmodel.IsDualWieldRight = true
	end
	currentWeapon:Equip()
	ViewmodelManager:Equip(currentWeapon, "Right", 10)

	leftWeapon.IsDualWieldLeft = true
	if leftWeapon.Viewmodel then
		leftWeapon.Viewmodel.ForceOneHanded = true
		leftWeapon.Viewmodel.LeftArmOnly = true
		leftWeapon.Viewmodel.IsMirrored = true
		leftWeapon.Viewmodel.UseArmModels = true
	end
	leftWeapon:Equip()
	ViewmodelManager:Equip(leftWeapon, "Left", 10)

	currentWeapon.MouseReleased = true
	leftWeapon.MouseReleased = true

	currentWeapon.ShootingInaccuracy = currentWeapon.ShootingInaccuracy or 0
	leftWeapon.ShootingInaccuracy = leftWeapon.ShootingInaccuracy or 0
	currentWeapon.Inaccuracy = currentWeapon.Inaccuracy or 0
	leftWeapon.Inaccuracy = leftWeapon.Inaccuracy or 0

	currentWeaponSetter(currentWeapon)
	lpc.CurrentWeapon = currentWeapon
	lpc:UpdateCurrentWeapon()

	weaponEquippedSignal:Fire(currentWeapon)
	ammoChangedSignal:Fire(true)

	lpc.States.DualWieldActive = true
	local playerState = PlayerHandler:GetPlayerState(game.Players.LocalPlayer)
	if playerState then
		playerState.SecondaryEquipped = weapon.WeaponId or false
		playerState.SecondaryWepId = weapon.WepId or false
	end

	return true
end

function DualWield:StartWithWeapons(p, options): boolean
	if debounce then
		return false
	end

	if not p or not options then
		return false
	end

	if not p.Config.CanDualWield or not options.Config.CanDualWield then
		return false
	end

	if p.Config.IsMelee or options.Config.IsMelee then
		return false
	end

	lazyLoad()

	if quickSwapModule and quickSwapModule:IsActive() then
		quickSwapModule:Cancel()
	end

	debounce = true
	kind = "Right"
	reloading = p.Reloading or false
	reloading2 = options.Reloading or false
	currentWeapon = p
	leftWeapon = options

	currentWeapon.IsDualWieldRight = true
	if currentWeapon.Viewmodel then
		currentWeapon.Viewmodel.ForceOneHanded = true
		currentWeapon.Viewmodel.RightArmOnly = true
		currentWeapon.Viewmodel.UseArmModels = true
		currentWeapon.Viewmodel.IsDualWieldRight = true
		FakeArmUtil:Hide(currentWeapon.Viewmodel.Model)
		ArmModelUtil:AttachArms(currentWeapon.Viewmodel.Model, true, false, false)
	end
	ViewmodelManager:SetArmRequest(currentWeapon, "Right")

	leftWeapon.IsDualWieldLeft = true
	leftWeapon.IsDualWieldFromInventory = true
	if leftWeapon.Viewmodel then
		leftWeapon.Viewmodel.ForceOneHanded = true
		leftWeapon.Viewmodel.LeftArmOnly = true
		leftWeapon.Viewmodel.IsMirrored = true
		leftWeapon.Viewmodel.UseArmModels = true
	end
	leftWeapon:Equip()
	ViewmodelManager:Equip(leftWeapon, "Left", 10)

	currentWeapon.MouseReleased = true
	leftWeapon.MouseReleased = true

	currentWeapon.ShootingInaccuracy = currentWeapon.ShootingInaccuracy or 0
	leftWeapon.ShootingInaccuracy = leftWeapon.ShootingInaccuracy or 0
	currentWeapon.Inaccuracy = currentWeapon.Inaccuracy or 0
	leftWeapon.Inaccuracy = leftWeapon.Inaccuracy or 0

	currentWeaponSetter(currentWeapon)
	lpc.CurrentWeapon = currentWeapon
	lpc:UpdateCurrentWeapon()

	weaponEquippedSignal:Fire(currentWeapon)
	ammoChangedSignal:Fire(true)

	lpc.States.DualWieldActive = true
	local playerState = PlayerHandler:GetPlayerState(game.Players.LocalPlayer)
	if playerState then
		playerState.SecondaryEquipped = options.WeaponId or false
		playerState.SecondaryWepId = options.WepId or false
	end

	return true
end

function DualWield:Stop(): boolean
	if not debounce then
		return false
	end

	lazyLoad()

	if leftWeapon then
		if leftWeapon.Viewmodel then
			ArmModelUtil:DetachArms(leftWeapon.Viewmodel.Model)

			leftWeapon.Viewmodel.ForceOneHanded = false
			leftWeapon.Viewmodel.LeftArmOnly = false
			leftWeapon.Viewmodel.IsMirrored = false
			leftWeapon.Viewmodel.UseArmModels = false
		end
		ViewmodelManager:Unequip(leftWeapon)
		leftWeapon:ForceUnequip()

		local _isDualWieldFromInventory = leftWeapon.IsDualWieldFromInventory
		leftWeapon.IsDualWieldLeft = nil
		leftWeapon.IsDualWieldFromInventory = nil
		leftWeapon = nil
	end

	if currentWeapon then
		currentWeapon.IsDualWieldRight = nil
		if currentWeapon.Viewmodel then
			currentWeapon.Viewmodel.ForceOneHanded = false
			currentWeapon.Viewmodel.RightArmOnly = false
			currentWeapon.Viewmodel.UseArmModels = false
			currentWeapon.Viewmodel.IsDualWieldRight = false
			ArmModelUtil:DetachArms(currentWeapon.Viewmodel.Model)
		end
		ViewmodelManager:SetArmRequest(currentWeapon, "Both")
		FakeArmUtil:Show(currentWeapon.Viewmodel.Model)

		currentWeaponSetter(currentWeapon)
		lpc.CurrentWeapon = currentWeapon
		lpc:UpdateCurrentWeapon()
	end

	debounce = false
	currentWeapon = nil
	kind = "Right"
	reloading = false
	reloading2 = false

	ammoChangedSignal:Fire(true)

	lpc.States.DualWieldActive = false
	local playerState = PlayerHandler:GetPlayerState(game.Players.LocalPlayer)
	if playerState then
		playerState.SecondaryEquipped = false
		playerState.SecondaryWepId = false
	end

	return true
end

function DualWield:Fire()
	if not debounce then
		return false
	end

	if reloading and reloading2 then
		return false
	end

	local isAuto = currentWeapon and currentWeapon.FireMode == "Auto"
	local isAuto2 = leftWeapon and leftWeapon.FireMode == "Auto"

	local v

	if isAuto and isAuto2 then
		local v2 = currentWeapon and currentWeapon.IsEquipped and not reloading

		local v3 = leftWeapon and leftWeapon.IsEquipped and not reloading2

		if v2 and v3 then
			local lastShot = currentWeapon.LastShot or 0
			local lastShot2 = leftWeapon.LastShot or 0
			v = lastShot <= lastShot2 and currentWeapon or leftWeapon
		elseif v2 then
			v = currentWeapon
		elseif v3 then
			v = leftWeapon
		end
	else
		v = kind == "Right" and currentWeapon or leftWeapon

		local reloading3 = v == currentWeapon and reloading or v == leftWeapon and reloading2
		if reloading3 then
			v = kind == "Right" and leftWeapon or currentWeapon
			local reloading4 = v == currentWeapon and reloading or v == leftWeapon and reloading2
			if reloading4 then
				return false
			end
		end
	end

	if not v or not v.IsEquipped then
		return false
	end

	currentWeaponSetter(v)

	return true, v
end

function DualWield:Alternate()
	if not debounce then
		return
	end
	if kind == "Right" then
		kind = "Left"
	else
		kind = "Right"
	end
end

function DualWield:IsAutoMode()
	if not debounce then
		return false
	end
	local isAuto = currentWeapon and currentWeapon.FireMode == "Auto"
	local isAuto2 = leftWeapon and leftWeapon.FireMode == "Auto"
	return isAuto and isAuto2
end

function DualWield:FireBoth(p: number, p2: number)
	if not debounce then
		return false, false
	end

	local flag = false
	local flag2 = false

	if
		currentWeapon
		and currentWeapon.IsEquipped
		and not reloading
		and os.clock() - p >= (currentWeapon.LastShot or 0)
		and currentWeapon.MouseReleased
		and currentWeapon.Ammo > 0
		and (not currentWeapon.ReloadingTime or currentWeapon.ReloadingTime <= 0)
		and not currentWeapon.Busy
	then
		flag = true
	end

	if
		leftWeapon
		and leftWeapon.IsEquipped
		and not reloading2
		and os.clock() - p2 >= (leftWeapon.LastShot or 0)
		and leftWeapon.MouseReleased
		and leftWeapon.Ammo > 0
		and (not leftWeapon.ReloadingTime or leftWeapon.ReloadingTime <= 0)
		and not leftWeapon.Busy
	then
		flag2 = true
	end

	return flag, flag2
end

function DualWield:Reload(kind: string)
	if not debounce then
		return false
	end

	local v = currentWeapon and currentWeapon.Ammo < (currentWeapon.Config.Ammo or 30) and not reloading

	local v2 = leftWeapon and leftWeapon.Ammo < (leftWeapon.Config.Ammo or 30) and not reloading2

	if kind == "Right" and v then
		reloading = true
		currentWeapon:Reload()
		return true, currentWeapon
	elseif kind == "Left" and v2 then
		reloading2 = true
		leftWeapon:Reload()
		return true, leftWeapon
	end

	local flag = false
	if v then
		reloading = true
		currentWeapon:Reload()
		flag = true
	end
	if v2 then
		reloading2 = true
		leftWeapon:Reload()
		flag = true
	end

	return flag, v and v2 and "Both" or v and currentWeapon or leftWeapon
end

function DualWield:AutoReload(object): boolean
	if not debounce then return false end

	if object == currentWeapon and not reloading then
		if object.Ammo <= 0 and object.StoredAmmo > 0 then
			reloading = true
			object:Reload()
			return true
		end
	elseif object == leftWeapon and not reloading2 and object.Ammo <= 0 and object.StoredAmmo > 0 then
		reloading2 = true
		object:Reload()
		return true
	end

	return false
end

function DualWield:ReloadComplete(p)
	if p == currentWeapon then
		reloading = false
	elseif p == leftWeapon then
		reloading2 = false
	else
		reloading = false
		reloading2 = false
	end
end

function DualWield:Cleanup()
	if not debounce then
		return
	end

	lazyLoad()

	local RunService = game:GetService("RunService")

	local function ForceDisableViewmodel(weapon)
		if not weapon or not weapon.Viewmodel then return end
		local viewmodel = weapon.Viewmodel
		pcall(function() RunService:UnbindFromRenderStep(viewmodel.Name) end)
		if viewmodel.Model then viewmodel.Model.Parent = nil end
		if viewmodel.UseArmModels then ArmModelUtil:DetachArms(viewmodel.Model) end
		viewmodel.Enabled = false
	end

	ForceDisableViewmodel(leftWeapon)
	ForceDisableViewmodel(currentWeapon)

	if leftWeapon then
		ViewmodelManager:Unequip(leftWeapon)
	end
	if currentWeapon then
		ViewmodelManager:Unequip(currentWeapon)
	end

	if leftWeapon then
		leftWeapon.IsDualWieldLeft = nil
		leftWeapon.IsEquipped = false
		if leftWeapon.Config.OnUnequipped then
			task.spawn(leftWeapon.Config.OnUnequipped, leftWeapon)
		end

		if leftWeapon.Viewmodel then
			leftWeapon.Viewmodel.ForceOneHanded = false
			leftWeapon.Viewmodel.LeftArmOnly = false
			leftWeapon.Viewmodel.IsMirrored = false
			leftWeapon.Viewmodel.UseArmModels = false
		end
	end
	if currentWeapon then
		currentWeapon.IsDualWieldRight = nil
		currentWeapon.IsEquipped = false
		if currentWeapon.Config.OnUnequipped then
			task.spawn(currentWeapon.Config.OnUnequipped, currentWeapon)
		end

		if currentWeapon.Viewmodel then
			currentWeapon.Viewmodel.ForceOneHanded = false
			currentWeapon.Viewmodel.RightArmOnly = false
			currentWeapon.Viewmodel.UseArmModels = false
			currentWeapon.Viewmodel.IsDualWieldRight = false
		end
	end

	debounce = false
	leftWeapon = nil
	currentWeapon = nil
	reloading = false
	reloading2 = false
end

return DualWield