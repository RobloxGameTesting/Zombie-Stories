local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local common = ReplicatedStorage.common
local sharedResources = ReplicatedStorage.common.SharedResources
local redEvents = ReplicatedStorage.common.RedEvents
local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local Ignore = workspace:WaitForChild("Ignore")

local parent = script.Parent
local classes = parent.Parent:WaitForChild("Classes")
local utils = parent.Parent:WaitForChild("Utils")
local Shared = parent.Parent:WaitForChild("Shared")

local Resources = script:WaitForChild("Resources")
local Dry = Resources:FindFirstChild("Dry")

local WeaponControllerUtils = script:WaitForChild("WeaponControllerUtils")

local net = ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")

local LocalPlayerController = require(parent:WaitForChild("LocalPlayerController"))
local CameraController = require(parent:WaitForChild("CameraController"))
local Signal = require("@game/ReplicatedStorage/common/Signal")
local HUDService = require(common:WaitForChild("HUDService"))
local Weapon = require(classes:WaitForChild("Weapon"))
local BindUtil = require(common:WaitForChild("BindUtil"))
local SoundUtil = require(utils:WaitForChild("SoundUtil"))
local SharedSprings = require(Shared:WaitForChild("SharedSprings"))
local Melee = require(WeaponControllerUtils:WaitForChild("Melee"))
local AutoShoot = require(WeaponControllerUtils.AutoShoot)
local Settings = require(common.Settings)
local Fusion = require(game:GetService("ReplicatedStorage").Packages.Fusion)
local peek = Fusion.peek
local LoopSFX = require(WeaponControllerUtils.LoopSFX)
local AttachmentsRoot = require(sharedResources.Attachments.AttachmentSystem.AttachmentsRoot)
local ShellSystem = require(classes.Viewmodel.ViewmodelUtils.ShellSystem)
local ViewmodelManager = require(parent.ViewmodelManager)
local StatusCore = require(ReplicatedStorage.common.StatusCore)

local QuickSwap = require(WeaponControllerUtils.QuickSwap)
local DualWield = require(WeaponControllerUtils.DualWield)
local OffHand = require(WeaponControllerUtils.OffHand)
local OffHandChecks = require(WeaponControllerUtils.OffHandChecks)

local Fusion2 = require(ReplicatedStorage.Packages.Fusion)

local SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)

local FrameworkEvents = require(redEvents.Framework.FrameworkEvents)
local humanoid = LocalPlayerController.humanoid
local currentWeapon, v, slot, v2, slot2, v3, flag, sum, v4, v5
local inventory = {}
local entries = {}
local state = { X = 0, Y = 0 }

local CancelReload = FrameworkEvents.CancelReload

local Equipped = FrameworkEvents.Equipped
local WeaponUse = FrameworkEvents.WeaponUse

local list = {}

local flag2, flag3, flag4, flag5, isTouch
local lastValue

local dict = {}

local function swapLocked(): boolean -- 5 equivalent calls inferred from this helper
	return next(dict) ~= nil
		or StatusCore.getWeaponBonus(LocalPlayerController.States, currentWeapon and currentWeapon.Config, "CantSwap") > 0
end

local function firingLocked(): boolean -- 4 equivalent calls inferred from this helper
	return StatusCore.getWeaponBonus(LocalPlayerController.States, currentWeapon and currentWeapon.Config, "CantFire") > 0
end

local v6
local flag6 = false
local vector

local priority = Enum.RenderPriority.Input.Value + 1

local WeaponController = {}

WeaponController.EquippedSlot = Signal.new()
WeaponController.FireModeChanged = Signal.new()
WeaponController.WeaponEquipped = Signal.new()
WeaponController.WeaponUnequipped = Signal.new()
WeaponController.XPChanged = Signal.new()
WeaponController.AmmoChanged = Signal.new()
WeaponController.InventoryChanged = Signal.new()
WeaponController.Reloaded = Signal.new()
WeaponController.TargetChanged = Signal.new()
WeaponController.InaccuracyUpdated = Signal.new()
WeaponController.GunFired = Signal.new()

local function initializeModules()
	local v = {
		LPC = LocalPlayerController,
		Inventory = inventory,
		CurrentWeaponGetter = function() return currentWeapon end,
		CurrentWeaponSetter = function(p) currentWeapon = p end,
		EquippedEvent = Equipped,
		WeaponEquippedSignal = WeaponController.WeaponEquipped,
		AmmoChangedSignal = WeaponController.AmmoChanged,
		SetSwappingDisabled = function(swappingDisabled) v2 = swappingDisabled end,
		OffHand = OffHand,
	}

	QuickSwap:Init(v)

	v.QuickSwapModule = QuickSwap
	DualWield:Init(v)

	v.DualWieldModule = DualWield
	OffHand:Init(v)
end

local function GetActiveWeapons() -- 2 equivalent calls inferred from this helper
	return DualWield:GetActiveWeapons()
end

function WeaponController:Parried()
	if currentWeapon then
		currentWeapon.Parried = true

		local parryWindowBonus = Fusion2.peek(SkillTreeData.ParryWindowBonus) or 0
		currentWeapon.ParryTime = os.clock() + (currentWeapon.Config.ParryWindow * 2 or 0) + parryWindowBonus
		if currentWeapon.Config.Parried then
			currentWeapon.Config.Parried(currentWeapon)
		end
		CameraController.CameraShaker:ShakeOnce(7, 7, 0, 1, Vector3.new(), Vector3.one)
	end
end

function WeaponController:Blocked()
	if currentWeapon then
		if currentWeapon.Config.Blocked then
			currentWeapon.Config.Blocked(currentWeapon)
		end
		SoundUtil:PlaySound(currentWeapon.Config.BlockSFX or { SoundId = "7058511525" })
		CameraController.CameraShaker:ShakeOnce(7, 7, 0, 1, Vector3.new(), Vector3.one)
	end
end

function WeaponController:GetTotalHotbarSlots()
	if entries then
		return #entries
	end
	return 0
end

function WeaponController:GetEquippedSlot()
	if state then
		return state.X
	end
	return 0
end

function WeaponController:SwapWeaponXbox(p: number)
	if LocalPlayerController.States.IsDead or swapLocked() then -- inferred equivalent call
		return
	end

	local hasLastStand = LocalPlayerController.States.IsDowned and Fusion2.peek(SkillTreeData.HasLastStand)
	if LocalPlayerController.States.IsDowned and not hasLastStand then
		return
	end

	local list = {}
	local count = if hasLastStand then 2 else 5
	for i = 1, count do
		if entries[i] and #entries[i] > 0 then
			for slotY, weapon in ipairs(entries[i]) do
				local cannotSwapTo = false
				if weapon.Config and weapon.Config.CannotSwapTo then
					if type(weapon.Config.CannotSwapTo) == "function" then
						cannotSwapTo = weapon.Config:CannotSwapTo(weapon)
					else
						cannotSwapTo = weapon.Config.CannotSwapTo
					end
				end
				if not cannotSwapTo then
					table.insert(list, {
						weapon = weapon,
						slotX = i,
						slotY = slotY,
					})
				end
			end
		end
	end

	if #list == 0 then
		slot = nil
		WeaponController.EquippedSlot:Fire(nil)
		state.X = 0
		state.Y = 0
		LocalPlayerController.BlockPressed = false
		return
	end

	local foundIndex
	for i, item in ipairs(list) do
		if item.slotX == state.X and item.slotY == state.Y then
			foundIndex = i
			break
		end
	end

	local v

	if foundIndex then
		v = foundIndex + p
		if v > #list then
			v = 1
		elseif v < 1 then
			v = #list
		end
	else
		v = 1
	end

	local item = list[v]
	state.X = item.slotX
	state.Y = item.slotY
	slot = item.weapon.Slot
	WeaponController.EquippedSlot:Fire(slot)
	LocalPlayerController.BlockPressed = false
end

function WeaponController:SwapWeapon(x)
	if LocalPlayerController.States.IsDead or swapLocked() then -- inferred equivalent call
		return
	end

	if LocalPlayerController.States.IsDowned then
		if not Fusion2.peek(SkillTreeData.HasLastStand) then
			return
		end

		local text = tostring(x)
		if text ~= "1" and text ~= "2" then
			return
		end
	end

	local entry = entries[x]
	if not entry or #entry == 0 then
		slot = nil
		WeaponController.EquippedSlot:Fire(nil)
		state.X = 0
		state.Y = 0
		LocalPlayerController.BlockPressed = false
		return
	end

	local len = #entry
	local flag = state.X == x
	local y = if flag then state.Y + 1 else 1

	for i = 0, len - 1 do
		local y2 = y + i

		if y2 > len then
			if flag then
				slot = nil
				WeaponController.EquippedSlot:Fire(nil)
				state.X = 0
				state.Y = 0
				LocalPlayerController.BlockPressed = false
				return
			end

			y2 = (y2 - 1) % len + 1
		end

		local entry2 = entry[y2]
		if entry2 then
			local cannotSwapTo = false
			if entry2.Config and entry2.Config.CannotSwapTo then
				if type(entry2.Config.CannotSwapTo) == "function" then
					cannotSwapTo = entry2.Config:CannotSwapTo(entry2)
				else
					cannotSwapTo = entry2.Config.CannotSwapTo
				end
			end

			if not cannotSwapTo then
				state.X = x
				state.Y = y2
				slot = entry2.Slot

				WeaponController.EquippedSlot:Fire(slot)
				LocalPlayerController.BlockPressed = false
				return
			end
		end
	end

	LocalPlayerController.BlockPressed = false
end

function WeaponController:ClassicWeaponSwap(value: number?)
	if not v4 then
		v4 = 1
	end
	if slot then
		v4 += 1 * (value or 1)
	end

	local count = 0
	local v = #inventory + 1
	while count < v do
		if not inventory[v4] then
			v4 = 1
		end
		if inventory[v4] then
			local entry = inventory[v4]
			local cannotSwapTo = false
			if entry.Config and entry.Config.CannotSwapTo then
				if type(entry.Config.CannotSwapTo) == "function" then
					cannotSwapTo = entry.Config:CannotSwapTo(entry)
				else
					cannotSwapTo = entry.Config.CannotSwapTo
				end
			end
			if cannotSwapTo then
				v4 += 1 * (value or 1)
				if v4 < 1 then
					v4 = #inventory
				end
				count += 1
			else
				WeaponController:SwapWeapon(inventory[v4].HotbarSlot)
				return
			end
		else
			WeaponController:SwapWeapon(v4)
			return
		end
	end
end

function WeaponController:Reload()
	if QuickSwap:IsActive() then
		QuickSwap:Complete()
	end

	if OffHand:IsActive() then
		return
	end

	if DualWield:IsActive() then
		local result = DualWield:Reload()
		if result then
			currentWeapon = DualWield:GetRightWeapon()
			LocalPlayerController.CurrentWeapon = currentWeapon
			LocalPlayerController:UpdateCurrentWeapon()
		end
		return
	end

	if currentWeapon then
		local delayPerShot = currentWeapon.Config.DelayPerShot
		if LocalPlayerController.FocusEnabled then
			delayPerShot /= 2
		end
		if currentWeapon.Config.PrimeAction and not (os.clock() - delayPerShot >= (currentWeapon.LastShot or 0)) then
			return
		end
		currentWeapon.Bursting = false
		currentWeapon.CurrentShot = 1
		currentWeapon:Reload()
	end
end

function WeaponController:CycleFiremode()
	if currentWeapon and #currentWeapon.Config.FireMode > 1 and not currentWeapon.Bursting then
		currentWeapon.SelFireMode += 1
		if not currentWeapon.Config.FireMode[currentWeapon.SelFireMode] then
			currentWeapon.SelFireMode = 1
		end
		currentWeapon.FireMode = currentWeapon.Config.FireMode[currentWeapon.SelFireMode]
		WeaponController.FireModeChanged:Fire(currentWeapon.FireMode)
		currentWeapon.Viewmodel:ChangedFiremode()
		SoundService:PlayLocalSound(Resources.FireSelector)
	end
end

function WeaponController:ForceUnequip()
	if currentWeapon then
		local currentWeapon2 = currentWeapon
		local isActive = DualWield:IsActive()
		local quickSwapIsActive = QuickSwap:IsActive()
		UnequipWeapon()
		if not isActive and not quickSwapIsActive and currentWeapon2.IsEquipped ~= false then
			currentWeapon2:ForceUnequip()
		end
		slot = nil
		WeaponController.EquippedSlot:Fire(nil)

		state.X = 0
		state.Y = 0
	end
end

function WeaponController:SetEquipLocked(key: string, locked: boolean)
	dict[key] = if locked then true else nil
end

function WeaponController:DisableSwapping(flag: boolean?)
	v2 = if flag == nil or flag then true else false
end

function WeaponController:SetWeaponsEnabled(weaponsEnabled: boolean)
	if weaponsEnabled then
		WeaponController:DisableSwapping(false)
		WeaponController:SwapWeapon(1)
	else
		WeaponController:DisableSwapping(true)
		WeaponController:ForceUnequip()
	end
end

function WeaponController:SetInputMethod(inputMethod: string)
	isTouch = inputMethod == "Touch"
end

local function findTwoHandedAbility()
	for k, v in inventory do
		if v.Config and v.Config.IsTwoHandedAbility then
			local cannotSwapTo = false
			if v.Config.CannotSwapTo then
				if type(v.Config.CannotSwapTo) == "function" then
					cannotSwapTo = v.Config:CannotSwapTo(v)
				else
					cannotSwapTo = v.Config.CannotSwapTo
				end
			end
			if not cannotSwapTo then
				return k
			end
		end
	end
	return nil
end

function WeaponController:UseOffHand(): boolean
	if swapLocked() then -- inferred equivalent call
		return false
	end

	if currentWeapon and currentWeapon.Config and currentWeapon.Config.IsTwoHandedAbility then
		if slot and slot ~= currentWeapon.Slot then
			return false
		end
		if v then
			return false
		end

		if currentWeapon.Config.Use then
			function currentWeapon.FireServerDeployEvent()
				WeaponUse:FireServer()
			end
			currentWeapon.Config:Use(currentWeapon)
		end
		return true
	end

	if not OffHand:IsActive() and OffHandChecks.CanUseWithCurrentWeapon(currentWeapon) then
		for k, v7 in inventory do
			local canUseItem = OffHandChecks.CanUseItem(v7, currentWeapon)
			if canUseItem and OffHand:UseItem(k) then
				return true
			end
		end
	end

	local twoHandedAbility = findTwoHandedAbility()
	if twoHandedAbility then
		local entry = inventory[twoHandedAbility]

		v6 = slot
		vector = { X = state.X, Y = state.Y }
		flag6 = true
		slot = twoHandedAbility

		if entry and entry.HotbarSlot then
			state.X = entry.HotbarSlot

			state.Y = 1
			if entries[entry.HotbarSlot] then
				for y, v7 in entries[entry.HotbarSlot] do
					if v7 == entry then
						state.Y = y
						break
					end
				end
			end
		end

		WeaponController.EquippedSlot:Fire(twoHandedAbility)
		return true
	end

	return false
end

function WeaponController:CancelOffHand(): boolean
	if flag6 then
		if currentWeapon and currentWeapon.Config and currentWeapon.Config.CancelPreActivation then
			currentWeapon.Config:CancelPreActivation(currentWeapon)
		end

		slot = v6
		WeaponController.EquippedSlot:Fire(v6)
		if vector then
			state.X = vector.X
			state.Y = vector.Y
		end
		flag6 = false
		v6 = nil
		vector = nil
		return true
	end

	if OffHand:IsActive() then
		OffHand:Cancel()
		return true
	end
	return false
end

function WeaponController:GetCurrentWeapon()
	return currentWeapon
end

function WeaponController:StartQuickSwap(p)
	return QuickSwap:Start(p)
end

function WeaponController:CompleteQuickSwap()
	return QuickSwap:Complete()
end

function WeaponController:CancelQuickSwap(flag: boolean?)
	return QuickSwap:Cancel(flag)
end

function WeaponController:IsQuickSwapActive()
	return QuickSwap:IsActive()
end

function WeaponController:StartDualWield(p)
	return DualWield:Start(p)
end

function WeaponController:StartDualWieldWithWeapons(p, p2)
	return DualWield:StartWithWeapons(p, p2)
end

function WeaponController:StopDualWield()
	return DualWield:Stop()
end

function WeaponController:IsDualWieldActive()
	return DualWield:IsActive()
end

function WeaponController:GetDualWieldWeapons()
	return DualWield:GetWeapons()
end

function WeaponController:DualWieldFire()
	if firingLocked() then -- inferred equivalent call
		return false
	end
	return DualWield:Fire()
end

function WeaponController:DualWieldAlternate()
	return DualWield:Alternate()
end

function WeaponController:IsDualWieldAutoMode()
	return DualWield:IsAutoMode()
end

function WeaponController:DualWieldFireBoth(p, p2)
	if firingLocked() then -- inferred equivalent call
		return false, false
	end
	return DualWield:FireBoth(p, p2)
end

function WeaponController:DualWieldReload(p)
	return DualWield:Reload(p)
end

function WeaponController:DualWieldAutoReload(p)
	return DualWield:AutoReload(p)
end

function WeaponController:DualWieldReloadComplete(p)
	DualWield:ReloadComplete(p)
	WeaponController.AmmoChanged:Fire(true)
end

function WeaponController:UseOffHandItem(p)
	if swapLocked() then -- inferred equivalent call
		return false
	end
	return OffHand:UseItem(p)
end

function WeaponController:CancelOffHandItem()
	return OffHand:Cancel()
end

function WeaponController:OffHandItemComplete()
	return OffHand:Complete()
end

function WeaponController:IsOffHandActive()
	return OffHand:IsActive()
end

function WeaponController:GetOffHandItem()
	return OffHand:GetItem()
end

function UnequipWeapon()
	QuickSwap:Cleanup()

	DualWield:Cleanup()

	OffHand:Cleanup()

	if currentWeapon then
		ViewmodelManager:Unequip(currentWeapon)
		if currentWeapon.Viewmodel then
			currentWeapon.Viewmodel:SetEnabled(false)
		end
	end

	addToLast2Weapons(false)
	currentWeapon = nil
	v = false
	WeaponController._swapToken = nil
	LocalPlayerController.CurrentWeapon = nil
	LocalPlayerController:UpdateCurrentWeapon()
	WeaponController.WeaponUnequipped:Fire()
	local staminaDisplay = HUDService.Elements.StaminaDisplay
	if staminaDisplay then
		staminaDisplay:SetPlacement(false)
	end
	if Dry then Dry:Stop() end
end

function addToLast2Weapons(p)
	table.insert(list, p)
	if #list > 2 then
		table.remove(list, 1)
	end
end

function getLastWeapon()
	if list[1] then
		return list[1]
	end
	return nil
end

function SwapWeapon(key, flag)
	if Dry then Dry:Stop() end
	if currentWeapon then
		currentWeapon.Bursting = false
		currentWeapon.CurrentShot = 1
	end

	if LocalPlayerController.States.IsDead or v or v2 or next(dict) ~= nil or not flag and swapLocked() then -- inferred equivalent call
		return
	end

	if not flag and key and inventory[key] then
		local entry = inventory[key]

		if QuickSwap:IsActive() then
			local primaryWeapon = QuickSwap:GetPrimaryWeapon()
			if primaryWeapon and entry == primaryWeapon then
				QuickSwap:Cancel()
				return
			end
			if entry == currentWeapon then
				QuickSwap:Complete()
				return
			end
			QuickSwap:Cancel()
		elseif
			currentWeapon
			and entry.Config.IsAPistol
			and not currentWeapon.Config.IsMelee
			and not currentWeapon.Config.IsAPistol
			and QuickSwap:Start(key)
		then
			return
		end
	elseif QuickSwap:IsActive() then
		QuickSwap:Cancel()
	end

	if not flag and key and inventory[key] and currentWeapon then
		local entry = inventory[key]
		if
			currentWeapon.Config.CanDualWield
			and entry.Config.CanDualWield
			and currentWeapon.WeaponId == entry.WeaponId
			and entry ~= currentWeapon
			and not DualWield:IsActive()
		then
			print(string.format(
				"[WeaponController-DEBUG] Auto-dual-wield triggered: %s + %s",
				currentWeapon.Name or "Unknown",
				entry.Name or "Unknown"
			))
			if DualWield:StartWithWeapons(currentWeapon, entry) then
				return
			end
		end
	end

	if DualWield:IsActive() then
		local v7 = key and inventory[key]
		local weapons, v8 = DualWield:GetWeapons()
		local v9 = v7 and (v7 == weapons or v7 == v8)

		if not key then
			DualWield:Stop()
			UnequipWeapon()
			slot = nil
			WeaponController.EquippedSlot:Fire(nil)
			return
		elseif v9 then
			return
		end
		DualWield:Stop()
	end

	if OffHand:IsActive() then
		local v7 = key and inventory[key]
		local item = OffHand:GetItem()
		local primaryWeapon = OffHand:GetPrimaryWeapon()

		if not key then
			OffHand:Cancel()
			return
		elseif v7 == item then
			OffHand:Cancel()
			return
		elseif v7 == primaryWeapon then
			OffHand:Cancel()
			return
		end

		OffHand:Cancel()
	end

	if currentWeapon and currentWeapon.Config and currentWeapon.Config.IsTwoHandedAbility then
		local v7 = key and inventory[key]

		if not v7 or v7 ~= currentWeapon then
			if currentWeapon.Config.CancelPreActivation then
				currentWeapon.Config:CancelPreActivation(currentWeapon)
			end

			flag6 = false
			v6 = nil
			vector = nil
		end
	end

	if not flag and key and inventory[key] then
		local entry = inventory[key]
		local canUseItem = OffHandChecks.CanUseItem(entry, currentWeapon)
		local canUseWithCurrentWeapon = OffHandChecks.CanUseWithCurrentWeapon(currentWeapon)
		if canUseItem and canUseWithCurrentWeapon and OffHand:UseItem(key) then
			if currentWeapon then
				for k, v7 in inventory do
					if v7 == currentWeapon then
						slot = k
						return
					end
				end
			end
			return
		end
	end

	if currentWeapon then
		v = key or true

		local swapToken = {}
		WeaponController._swapToken = swapToken

		if currentWeapon.AutoLoop and currentWeapon.AutoLoop.Playing then
			currentWeapon.AutoLoop:Stop()
			currentWeapon.AutoLoopEnd:Play()
		end

		local currentWeapon2 = currentWeapon
		ViewmodelManager:Unequip(currentWeapon2)

		local quickEquip = key and inventory[key] and inventory[key].QuickEquip
		if flag or quickEquip then
			currentWeapon:ForceUnequip()
		else
			SoundUtil:PlaySound(currentWeapon.Config.UnequipSFX)
			local result = currentWeapon:Unequip()

			if WeaponController._swapToken ~= swapToken then
				return
			end
			if result then
				local viewmodelPriority = currentWeapon2.Config.ViewmodelPriority or 10
				ViewmodelManager:Equip(currentWeapon2, "Both", viewmodelPriority)
				v = false
				return
			end
		end

		Equipped:FireServer(nil)

		v = false
		if
			not flag
			and (
				not key
				or not inventory[key]
				or inventory[key] and currentWeapon and inventory[key].Slot == currentWeapon.Slot
			)
		then
			UnequipWeapon()
			return
		end
	end

	if flag then
		WeaponController.EquippedSlot:Fire(key)
		slot = key
	end

	if slot and inventory[slot] then
		currentWeapon = inventory[slot]
		Equipped:FireServer(slot)
		currentWeapon:Equip()

		local viewmodelPriority = currentWeapon.Config.ViewmodelPriority or 10
		ViewmodelManager:Equip(currentWeapon, "Both", viewmodelPriority)

		SoundUtil:PlaySound(currentWeapon.Config.DeploySFX)

		if inventory[key].Config.IsMelee then
			slot2 = key
		elseif inventory[key].Config.IsAPistol then
			v5 = key
		end

		addToLast2Weapons(slot)
		v3 = getLastWeapon()

		setupConfigurationChanges(inventory[slot])

		QuickSwap:ResumePausedReload(currentWeapon)

		WeaponController.WeaponEquipped:Fire(currentWeapon)
		WeaponController.AmmoChanged:Fire(true)
		LocalPlayerController.CurrentWeapon = currentWeapon
		LocalPlayerController:UpdateCurrentWeapon()

		if inventory[key].Config.IsTwoHandedAbility and flag6 and LocalPlayerController.OffHandPressed then
			function currentWeapon.FireServerDeployEvent()
				WeaponUse:FireServer()
			end

			function currentWeapon.OnDeploymentComplete()
				if flag6 and v6 then
					task.defer(function()
						slot = v6
						WeaponController.EquippedSlot:Fire(v6)

						if vector then
							state.X = vector.X
							state.Y = vector.Y
						end
						flag6 = false
						v6 = nil
						vector = nil
					end)
				end
			end

			task.defer(function()
				if currentWeapon and currentWeapon.Config.Use then
					currentWeapon.Config:Use(currentWeapon)
				end
			end)
		end
	end
end

function WeaponController:CaptureEquippedState()
	if not currentWeapon then
		return nil
	end
	return {
		inventorySlot = currentWeapon.Slot,
		hotbarSlot = state.X,
		hotbarSubSlot = state.Y,
	}
end

function WeaponController:RestoreEquippedState(data): boolean
	if type(data) ~= "table" or not data.inventorySlot or not inventory[data.inventorySlot] then
		return false
	end
	state.X = data.hotbarSlot or 0
	state.Y = data.hotbarSubSlot or 0
	SwapWeapon(data.inventorySlot, true)
	return currentWeapon == inventory[data.inventorySlot]
end

local configLoadedConnection
function setupConfigurationChanges(p)
	if configLoadedConnection then
		configLoadedConnection:Disconnect()
	end

	local function doChanges() -- 1 equivalent call inferred from this helper
		local staminaDisplay = HUDService.Elements.StaminaDisplay
		if staminaDisplay then
			staminaDisplay:SetPlacement(p.Config.IsMelee)
		end

		local aimFOVMultiplier = p.Config.AimFOVMultiplier
		if aimFOVMultiplier then
			CameraController:SetMagnificationSensitivity(aimFOVMultiplier)
		else
			CameraController:SetMagnificationSensitivity(1)
		end
	end

	configLoadedConnection = p.Viewmodel.ConfigLoaded:Connect(doChanges)
	doChanges() -- inferred equivalent call
end

function WeaponStepped(p)
	if
		currentWeapon
		and (
			not LocalPlayerController.hrp
			or not LocalPlayerController.hrp.Parent
			or not LocalPlayerController.humanoid.Humanoid
			or LocalPlayerController.humanoid.Humanoid.Health <= 0
		)
	then
		currentWeapon:ForceUnequip()
		UnequipWeapon()
		slot = nil
		WeaponController.EquippedSlot:Fire(nil)
		return
	end

	local v7 = 1
	local v8 = 1
	if LocalPlayerController.FocusEnabled then
		v7 = 2
		v8 = 0.5
	end

	if not ShellSystem.UsingViewmodelStep then
		ShellSystem:Update(p)
	end

	if currentWeapon and currentWeapon.Config and currentWeapon.Config.IsMelee then
		Melee.Think(currentWeapon, p, LocalPlayerController)
		WeaponController.Blocking = currentWeapon.Blocking
		if currentWeapon.Blocking and currentWeapon.ParryTime then
			WeaponController.Parrying = os.clock() <= currentWeapon.ParryTime
		elseif not currentWeapon.Blocking then
			currentWeapon.ParryTime = nil
			WeaponController.Parrying = false
		end
	else
		WeaponController.Blocking = false
		WeaponController.Parrying = false
	end

	if
		(
			not currentWeapon
			or not currentWeapon.Charging
			or currentWeapon
				and currentWeapon.Charging
				and LocalPlayerController:GetStamina() < (currentWeapon.Config.HeavyStaminaRequired or 9999999) * StatusCore.getWeaponMult(
					LocalPlayerController.States,
					currentWeapon.Config,
					"StaminaCostMult"
				)
		)
		and HUDService.Elements.StaminaDisplay
		and HUDService.Elements.StaminaDisplay.ChargeDisplay
	then
		HUDService.Elements.StaminaDisplay.ChargeDisplay = false
		HUDService.Elements.StaminaDisplay:ChargeNotReady()
	end
	local activeWeapons = GetActiveWeapons() -- inferred equivalent call
	for _, activeWeapon in activeWeapons do
		local config = activeWeapon.Config
		if not activeWeapon.ShootingInaccuracy then
			activeWeapon.ShootingInaccuracy = 0
		end

		local baseSpread = config.BaseSpread or config.Spread
		if baseSpread then
			local skill_WeaponSpreadMult = game.Players.LocalPlayer:GetAttribute("Skill_WeaponSpreadMult") or 1
			baseSpread *= GameState.Data.Variables.WeaponSpread * skill_WeaponSpreadMult
			baseSpread *= StatusCore.getWeaponMult(LocalPlayerController.States, config, "SpreadMult")
		end

		activeWeapon.ShootingInaccuracy = Lerp(
			activeWeapon.ShootingInaccuracy,
			0,
			math.min(p / (config.ShootingSpreadDecay or 0.3), 1)
		)

		local v9 = 1
		local flag7 = false

		if LocalPlayerController.States.Crouching or LocalPlayerController.States.Sliding then
			v9 *= config.CrouchSpreadReduction or 0.5
			flag7 = true
		elseif LocalPlayerController.States.Proning then
			v9 *= config.ProneSpreadReduction or 0.25
			flag7 = true
		end

		if activeWeapon.Aiming and activeWeapon.ADSStrength and activeWeapon.ADSStrength > 0.9 then
			if flag7 then
				v9 *= 1.65
			end
			v9 *= config.ADSSpreadReduction or 0.75
			activeWeapon.Inaccuracy = (baseSpread and math.deg(baseSpread) * 2 or 0) * v9
		else
			activeWeapon.Inaccuracy = (baseSpread and math.deg(baseSpread) * 2 or 0) * v9
			activeWeapon.Inaccuracy = activeWeapon.Inaccuracy
				+ activeWeapon.ShootingInaccuracy
				+ (if not LocalPlayerController.humanoid.HasLanded then config.AirSpread or 25 else 0)
		end
		activeWeapon.Inaccuracy = math.max(0, activeWeapon.Inaccuracy)
	end

	if #activeWeapons > 0 then
		WeaponController.InaccuracyUpdated:Fire()
	end

	if slot2 and not firingLocked() then -- inferred equivalent call
		local entry = inventory[slot2]

		local meleeSwingSpeedMult = Fusion2.peek(SkillTreeData.MeleeSwingSpeedMult) or 1
		local ratio = entry.Config.DelayPerShot / meleeSwingSpeedMult
		local flag7 = os.clock() - ratio >= (entry.LastShot or 0)
		if
			flag7
			and LocalPlayerController.BlockPressed
			and inventory[slot2]
			and LocalPlayerController:GetStamina() >= inventory[slot2].Config.StaminaRequired
			and not LocalPlayerController.States.IsDowned
		then
			if currentWeapon and currentWeapon.Slot == slot2 and not flag5 then
				flag4 = true
			else
				flag5 = true
				flag4 = false
				slot = slot2
				if entry then
					entry.QuickEquip = true
				end
			end
			flag = true
		elseif not LocalPlayerController.BlockPressed and flag and currentWeapon and currentWeapon.Slot == slot2 then
			flag = false
			if sum < 0.25 then
				flag3 = true

				if not flag4 then
					slot = v3
					flag5 = false
				end
			elseif not flag4 then
				slot = v3
				flag5 = false
			end
		elseif flag3 and currentWeapon and not currentWeapon.Meleeing and currentWeapon.Slot == slot2 and not flag4 then
			slot = v3
			flag5 = false
		end
		if LocalPlayerController.BlockPressed then
			sum += p
		else
			sum = 0
		end
	end

	if
		not (flag3 or currentWeapon and (not currentWeapon or currentWeapon.Meleeing))
		or flag3 and currentWeapon and currentWeapon.Slot ~= slot2
		or flag3 and currentWeapon and currentWeapon.Slot == slot2 and not currentWeapon.IsEquipped
		or flag3 and not currentWeapon
	then
		if flag3 then
			slot = slot2
		end
		if LocalPlayerController.States.IsDowned and not LocalPlayerController.States.IsDead then
			if Fusion2.peek(SkillTreeData.HasLastStand) then
				local text = tostring(slot)
				if text ~= "1" and text ~= "2" then
					if currentWeapon and (currentWeapon.Slot == "1" or currentWeapon.Slot == "2") then
						slot = currentWeapon.Slot
					else
						slot = v5
					end
				end
			else
				slot = v5
			end
		end
		if slot and inventory[slot] then
			if currentWeapon and currentWeapon ~= inventory[slot] or not currentWeapon then
				if not v and not v2 then
					SwapWeapon(slot)
				end
			elseif currentWeapon and currentWeapon == inventory[slot] and not currentWeapon.IsEquipped then
				currentWeapon.CancelUnequip = true
			end
		elseif not slot and currentWeapon and not v and not v2 then
			SwapWeapon()
		end
	end

	if WeaponController.MobileShootDown then
		WeaponController.PrimaryAttackDown = true
	elseif isTouch then
		WeaponController.PrimaryAttackDown = false
	end
	local result = AutoShoot:CheckTarget()
	if lastValue ~= result then
		WeaponController.TargetChanged:Fire(result)
		lastValue = result
	end

	if
		isTouch
		and peek(Settings.Controls.AutoShoot)
		and currentWeapon
		and not currentWeapon.Config.IsMelee
		and not currentWeapon.Config.Deployable
		and currentWeapon.Ammo > 0
		and currentWeapon.Primed ~= false
		and result
	then
		WeaponController.PrimaryAttackDown = true
		currentWeapon.MouseReleased = true
	elseif
		WeaponController.PrimaryAttackDown
		and isTouch
		and peek(Settings.Controls.AutoShoot)
		and not WeaponController.MobileShootDown
		and currentWeapon
		and not currentWeapon.Config.IsMelee
	then
		WeaponController.PrimaryAttackDown = false
	end

	if currentWeapon then local _fireWhileSprinting = currentWeapon.Config.FireWhileSprinting end

	local quickDrawActive = currentWeapon and currentWeapon.QuickDrawActive
	local v9 = not firingLocked() -- inferred equivalent call
		and (currentWeapon and currentWeapon.Config.IsMelee or not LocalPlayerController.States.Sprinting)
		and (quickDrawActive or not (SharedSprings.EquipSpring.Position > 0.1))

	if currentWeapon then
		local skill_ReloadSpeedMult = game.Players.LocalPlayer:GetAttribute("Skill_ReloadSpeedMult") or 1
		local reloadSpeedMult = Fusion2.peek(SkillTreeData.ReloadSpeedMult)
		local product = skill_ReloadSpeedMult * reloadSpeedMult

		if
			currentWeapon.Reloading
			and WeaponController.PrimaryAttackDown
			and currentWeapon.Config.UsesLoadLoop
			and currentWeapon.Ammo > 0
			and currentWeapon.MouseReleased
		then
			if currentWeapon.Config.UsesLoadLoop and currentWeapon.Config.LoadStopOnReload then
				currentWeapon.ReloadingTime = currentWeapon.Config.LoadStopTime * product
				currentWeapon.LoopStage = 3
			else
				currentWeapon.CancelReload = true
			end
		end

		if currentWeapon.ReloadingTime then
			if currentWeapon.ReloadingTime <= 0 or currentWeapon.CancelReload then
				currentWeapon.ReloadingTime = 0
				if currentWeapon.Config.UsesLoadLoop then
					if currentWeapon.LoopStage == 1 then
						if
							not currentWeapon.Config.ShouldNotCycleAfterReload
							and currentWeapon.Config.PrimeAction
							and currentWeapon.Ammo <= 0
						then
							currentWeapon.Priming = false
							currentWeapon.Primed = false
						end
						currentWeapon.CancelReload = false
						currentWeapon.LoopStage = 2
						currentWeapon.IncreasedAmmo = true
					end
					if currentWeapon.LoopStage == 2 then
						if
							currentWeapon.StoredAmmo <= 0
							or currentWeapon.Ammo >= currentWeapon.Config.Ammo
							or currentWeapon.CancelReload
						then
							currentWeapon.LoopStage = 3
						end
						if currentWeapon.IncreasedAmmo then
							if currentWeapon.LoopStage == 2 then
								local loadLoop = currentWeapon.Viewmodel.Animations.LoadLoop
								if loadLoop then
									loadLoop.Priority = Enum.AnimationPriority.Action4
									local length = loadLoop.Length
									local ratio = length
										/ (
											currentWeapon.Config.InsertAnimationTime
											or currentWeapon.Config.InsertTime
										)
									currentWeapon.Viewmodel:PlayAnimation(
										"LoadLoop",
										0,
										1,
										ratio * v7 / product
									)
								end
								currentWeapon.ReloadingTime = currentWeapon.Config.IncrAmmoCountTime * v8 * product

								currentWeapon.IncreasedAmmo = false
							end
						elseif currentWeapon.LoopStage == 2 then
							local ammoPerLoad = currentWeapon.Config.AmmoPerLoad or 1
							if ammoPerLoad > currentWeapon.StoredAmmo then
								ammoPerLoad = currentWeapon.StoredAmmo
							end
							if ammoPerLoad + currentWeapon.Ammo > currentWeapon.Config.Ammo then
								currentWeapon.Ammo = currentWeapon.Config.Ammo
							else
								currentWeapon.Ammo += ammoPerLoad
							end

							currentWeapon.StoredAmmo -= ammoPerLoad

							if currentWeapon.Config.AmmoUpdated then
								task.defer(function()
									local ammos = { Ammo = currentWeapon.Ammo, StoredAmmo = currentWeapon.StoredAmmo }
									currentWeapon.Config.AmmoUpdated(ammos, currentWeapon.Viewmodel.Model, {
										Ammo = currentWeapon.Ammo - ammoPerLoad,
										StoredAmmo = currentWeapon.StoredAmmo - ammoPerLoad,
									})
								end)
							end
							WeaponController.AmmoChanged:Fire()
							WeaponController.Reloaded:Fire()
							currentWeapon.ReloadingTime = (
								currentWeapon.Config.InsertTime - currentWeapon.Config.IncrAmmoCountTime
							)
								* v8
								* product

							currentWeapon.IncreasedAmmo = true
						end
					end

					if currentWeapon.LoopStage == 3 then
						local v10 = if currentWeapon.CancelReload then 0 else nil
						currentWeapon.Viewmodel:StopAnimation("LoadLoop", v10)
						currentWeapon.Viewmodel:StopAnimation("LoadIdle", v10)
						currentWeapon.Viewmodel:StopAnimation("LoadStart", v10)
						currentWeapon.Viewmodel:StopAnimation("LoadStartEmpty", v10)
						local loadStop = currentWeapon.Viewmodel.Animations.LoadStop
						if loadStop and not currentWeapon.CancelReload then
							local length = loadStop.Length
							local ratio = length
								/ (currentWeapon.Config.LoadStopAnimationTime or currentWeapon.Config.LoadStartTime)
							currentWeapon.Viewmodel:PlayAnimation("LoadStop", 0, 1, ratio * v7 / product)
						end
						local _cancelReload = currentWeapon.CancelReload
						currentWeapon.CancelReload = false
						currentWeapon.LoopStage = 4

						local currentWeapon2 = currentWeapon
						local slot3, ammo = currentWeapon2.Slot, currentWeapon2.Ammo
						task.defer(function()
							if currentWeapon2.IsDestroyed then
								return
							end
							CancelReload:Call({ slot3, ammo }):After(function(flag, newAmmo)
								if flag and newAmmo and currentWeapon2 and not currentWeapon2.IsDestroyed then
									local difference = ammo - currentWeapon2.Ammo
									newAmmo[1] -= difference
									currentWeapon2.newAmmo = newAmmo
									currentWeapon2.ServerFinishedReload = true
									currentWeapon2.Ammo = currentWeapon2.newAmmo[1]
									currentWeapon2.StoredAmmo = currentWeapon2.newAmmo[2]

									if currentWeapon2.Config.AmmoUpdated then
										task.defer(function()
											local ammos = {
												Ammo = currentWeapon2.Ammo,
												StoredAmmo = currentWeapon2.StoredAmmo,
											}
											currentWeapon2.Config.AmmoUpdated(
												ammos,
												currentWeapon2.Viewmodel.Model,
												ammos
											)
										end)
									end
									WeaponController.AmmoChanged:Fire()
									WeaponController.Reloaded:Fire()
									currentWeapon2.newAmmo = nil
								else
									warn(newAmmo)
								end
							end)
						end)
					elseif not currentWeapon.Reloaded and currentWeapon.LoopStage == 4 then
						currentWeapon.Reloading = false
						currentWeapon.Reloaded = true
						currentWeapon.CancelReload = false

						if DualWield:IsActive() then
							WeaponController:DualWieldReloadComplete(currentWeapon)
						end
					end
				elseif not currentWeapon.Reloaded then
					currentWeapon.Reloading = false

					if currentWeapon.Config.AmmoUpdated then
						task.defer(function()
							local ammos = { Ammo = currentWeapon.Ammo, StoredAmmo = currentWeapon.StoredAmmo }
							currentWeapon.Config.AmmoUpdated(ammos, currentWeapon.Viewmodel.Model, ammos)
						end)
					end
					if currentWeapon.newAmmo then
						print("Updated Client ammo: NewAmmo Object", currentWeapon.newAmmo)
						currentWeapon.Ammo = currentWeapon.newAmmo[1]
						currentWeapon.StoredAmmo = currentWeapon.newAmmo[2]
						WeaponController.AmmoChanged:Fire()
						WeaponController.Reloaded:Fire()
						currentWeapon.newAmmo = nil
					end
					currentWeapon.Reloaded = true
					currentWeapon:ReloadFinished()

					if DualWield:IsActive() then
						WeaponController:DualWieldReloadComplete(currentWeapon)
					end
				end
			else
				if not currentWeapon.Config.UsesLoadLoop then
					local reloadFocusActive = if LocalPlayerController.FocusEnabled then true else false
					if reloadFocusActive ~= (currentWeapon.ReloadFocusActive or false) then
						local v10 = if reloadFocusActive then 0.5 else 2
						currentWeapon.ReloadingTime *= v10
						if currentWeapon.ReloadCancelTime then
							currentWeapon.ReloadCancelTime *= v10
						end
						currentWeapon.ReloadFocusActive = reloadFocusActive
						if currentWeapon.Viewmodel and currentWeapon.Viewmodel.Animations then
							local animations = currentWeapon.Viewmodel.Animations
							local v11 = 1 / v10
							for _, key in { "Reload", "ReloadEmpty", "LoadStart", "LoadStartEmpty" } do
								local animation = animations[key]
								if animation and animation.IsPlaying then
									animation:AdjustSpeed(animation.Speed * v11)
									break
								end
							end
						end
					end
				end
				currentWeapon.ReloadingTime -= p
				if currentWeapon.ReloadingTime < (currentWeapon.ReloadCancelTime or 0) then
					if not currentWeapon.IsEquipped then
						currentWeapon.ReloadingTime = 0
					end
					if currentWeapon.newAmmo and not currentWeapon.MagInUpdate then
						currentWeapon.MagInUpdate = true
						currentWeapon.Ammo = currentWeapon.newAmmo[1]
						currentWeapon.StoredAmmo = currentWeapon.newAmmo[2]
						WeaponController.AmmoChanged:Fire()
						WeaponController.Reloaded:Fire()
						currentWeapon.newAmmo = nil
					end
				end
			end
		end
		if (currentWeapon.Ammo <= 0 or not v9) and currentWeapon.Bursting then
			currentWeapon.Bursting = false
			currentWeapon.CurrentShot = 1
		end
		if currentWeapon.Ammo <= 0 and not currentWeapon.Reloading and not currentWeapon.Config.IsMelee then
			if not WeaponController.PrimaryAttackDown then
				if Dry then Dry:Stop() end
			elseif Dry and not Dry.IsPlaying then
				Dry:Play()
			end
			if currentWeapon.StoredAmmo > 0 then
				if Dry then Dry:Stop() end

				if DualWield:IsActive() then
					WeaponController:DualWieldAutoReload(currentWeapon)
				else
					WeaponController:Reload()
				end
			end
		elseif Dry and Dry.IsPlaying then
			Dry:Stop()
		end

		local v10 = currentWeapon.Config.DelayPerShot / GameState.Data.Variables.FireRate

		if
			currentWeapon.FireMode ~= "Auto"
			and currentWeapon.FireMode ~= "Burst"
			and not currentWeapon.Config.IsMelee
		then
			v10 *= v8
		end

		if currentWeapon.Config.IsMelee then
			local meleeSwingSpeedMult = Fusion2.peek(SkillTreeData.MeleeSwingSpeedMult) or 1
			v10 /= meleeSwingSpeedMult
		end

		local config = currentWeapon.Config
		local fireMode, fireRate

		if currentWeapon.Aiming and config.ADSFireMode and config.ADSFireRate then
			fireMode = config.ADSFireMode
			fireRate = config.ADSFireRate

			if config.VariableShotgun then
				config.Damage = config.AimDmg
				config.BulletsPerShot = config.ADSPellets
			end
		elseif config.HipFireMode then
			fireMode = config.HipFireMode
			fireRate = config.HipFireRate

			if config.VariableShotgun then
				config.Damage = config.HipDmg
				config.BulletsPerShot = config.HipFirePellets
			end
		end

		if fireMode then
			currentWeapon.FireMode = fireMode
			config.DelayPerShot = fireRate
			WeaponController.FireModeChanged:Fire(fireMode)
		end

		local heavyDelayPerShot = currentWeapon.Config.HeavyDelayPerShot or currentWeapon.Config.FireRate
		if heavyDelayPerShot then
			heavyDelayPerShot = heavyDelayPerShot / GameState.Data.Variables.FireRate * 0.5 * v8

			if currentWeapon.Config.IsMelee then
				heavyDelayPerShot /= Fusion2.peek(SkillTreeData.MeleeSwingSpeedMult) or 1
			end
		end

		if
			v9
			and (WeaponController.PrimaryAttackDown or currentWeapon.Config.IsMelee or currentWeapon.Bursting)
			and not currentWeapon.Busy
		then
			if DualWield:IsActive() and WeaponController.PrimaryAttackDown then
				local dualWieldFire, v11 = WeaponController:DualWieldFire()
				if dualWieldFire and v11 then
					config = currentWeapon.Config
					v10 = (config.FireRate or config.DelayPerShot or 0.15) / GameState.Data.Variables.FireRate * v8
				end
			end

			local flag7 = os.clock() - v10 >= (currentWeapon.LastShot or 0)

			local weaponMult = StatusCore.getWeaponMult(
				LocalPlayerController.States,
				currentWeapon.Config,
				"StaminaCostMult"
			)

			local v11 = flag7
				and currentWeapon.MouseReleased
				and (currentWeapon.Config.IsMelee or currentWeapon.Ammo > 0)
				and (
					not currentWeapon.ReloadingTime
					or currentWeapon.ReloadingTime and currentWeapon.ReloadingTime <= 0 and currentWeapon.Reloaded
				)
				and (not currentWeapon.Config.PrimeAction or currentWeapon.Primed)
				and (
					currentWeapon.Charging
					or not currentWeapon.Config.StaminaRequired
					or LocalPlayerController:GetStamina() >= currentWeapon.Config.StaminaRequired * weaponMult
				)
				and not currentWeapon.Busy

			local v12 = 0
			if flag3 and not flag4 and currentWeapon.Config.StaminaUsed then
				local staminaUsed = currentWeapon.Config.StaminaUsed
				local quickMeleeStaminaCost = currentWeapon.Config.QuickMeleeStaminaCost
					or staminaUsed * (currentWeapon.Config.QuickMeleeStaminaMult or 1.5)
				v12 = (math.ceil(quickMeleeStaminaCost) - staminaUsed) * weaponMult
			end
			if
				flag3
				and (
					LocalPlayerController:GetStamina() < currentWeapon.Config.StaminaRequired * weaponMult + v12
					or not currentWeapon.Config.StaminaRequired
					or not flag7
				)
			then
				if flag7 and currentWeapon.Config.StaminaRequired then
					HUDService.Elements.StaminaDisplay:FlashRequired(currentWeapon.Config.StaminaRequired + v12)
				end
				currentWeapon.QuickEquip = nil
				flag3 = false
			end

			if currentWeapon.Config.CustomShouldFire and not currentWeapon.Config.CustomShouldFire(currentWeapon) then
				v11 = false
			end

			if
				currentWeapon.Config.StaminaRequired
				and LocalPlayerController:GetStamina() < currentWeapon.Config.StaminaRequired * weaponMult
				and WeaponController.PrimaryAttackDown
			then
				HUDService.Elements.StaminaDisplay:FlashRequired(currentWeapon.Config.StaminaRequired)
			end

			if v11 and currentWeapon.Config.Use then
				if currentWeapon.Config.IsTwoHandedAbility then
					function currentWeapon.FireServerDeployEvent()
						WeaponUse:FireServer()
					end
				else
					WeaponUse:FireServer()
				end
				currentWeapon.Config:Use(currentWeapon)
			elseif v11 then
				if WeaponController.PrimaryAttackDown and not currentWeapon.PrimaryAttackStart and v9 then
					currentWeapon.PrimaryAttackStart = os.clock()
					currentWeapon.Charging = true
				elseif not WeaponController.PrimaryAttackDown and currentWeapon.PrimaryAttackStart or flag3 then
					flag2 = true
				end

				if
					currentWeapon.Charging
					and os.clock() >= currentWeapon.PrimaryAttackStart + (currentWeapon.Config.ChargeTime or 9999)
					and LocalPlayerController:GetStamina() >= (currentWeapon.Config.HeavyStaminaRequired or 9999999) * weaponMult
					and HUDService.Elements.StaminaDisplay
					and not HUDService.Elements.StaminaDisplay.ChargeDisplay
				then
					HUDService.Elements.StaminaDisplay.ChargeDisplay = true
					HUDService.Elements.StaminaDisplay:ChargeReady()
				end

				if
					not currentWeapon.Config.IsMelee
					or flag2
					or currentWeapon.Charging and LocalPlayerController:GetStamina() <= 0
				then
					flag2 = false
					if currentWeapon.StartSFX and not currentWeapon.Config.HasSuppressor then
						LoopSFX:Start(currentWeapon)
					elseif currentWeapon.Config.ShootSingle then
						local shootSingle = currentWeapon.Config.ShootSingle
						if currentWeapon.Config.HasSuppressor and currentWeapon.Config.SuppressorShootSingle then
							shootSingle = currentWeapon.Config.SuppressorShootSingle
						end
						SoundUtil:PlaySound(shootSingle, nil, true)
					end
					if currentWeapon.Config.LayeredSFXs then
						for duration, layeredSFX in currentWeapon.Config.LayeredSFXs do
							if tonumber(duration) > 0 then
								for _, v13 in layeredSFX do
									task.delay(duration, function()
										SoundUtil:PlaySound(v13, nil, true)
									end)
								end
							else
								for _, v13 in layeredSFX do
									SoundUtil:PlaySound(v13, nil, true)
								end
							end
						end
					end
					if currentWeapon.AutoLoop and not currentWeapon.AutoLoop.Playing then
						currentWeapon.AutoLoop:Play()
					end

					local v13 = 100
					local flag8 = false
					if LocalPlayerController.States.Crouching then
						v13 = if config.CrouchSpreadReduction then config.CrouchSpreadReduction * 10 else 50
						flag8 = true
					end
					if LocalPlayerController.States.Proning then
						v13 = if config.ProneSpreadReduction then config.ProneSpreadReduction * 10 else 25
						flag8 = true
					end
					if currentWeapon.Aiming and currentWeapon.ADSStrength and currentWeapon.ADSStrength > 0.9 then
						if flag8 then
							v13 *= 1.65
						end
						v13 *= config.ADSSpreadReduction or 0.75
					end
					if config.Spread or config.BaseSpread then
						local skill_WeaponSpreadMult = game.Players.LocalPlayer:GetAttribute("Skill_WeaponSpreadMult")
							or 1
						local v14 = (config.BaseSpread or config.Spread)
							* GameState.Data.Variables.WeaponSpread
							* skill_WeaponSpreadMult
						v14 *= StatusCore.getWeaponMult(LocalPlayerController.States, config, "SpreadMult")

						currentWeapon.ShootingInaccuracy = currentWeapon.ShootingInaccuracy + v14 * v13
					end
					WeaponController.GunFired:Fire(currentWeapon)
					currentWeapon:Shoot()
					currentWeapon.PrimaryAttackStart = nil
					currentWeapon.Charging = false

					if not LocalPlayerController.States or not LocalPlayerController.States.InSwanSong then
						currentWeapon.Ammo = currentWeapon.Ammo - (currentWeapon.Config.AmmoPerShot or 1)
					end

					if currentWeapon.Config.AmmoUpdated then
						task.defer(function()
							local ammos = { Ammo = currentWeapon.Ammo, StoredAmmo = currentWeapon.StoredAmmo }
							currentWeapon.Config.AmmoUpdated(ammos, currentWeapon.Viewmodel.Model, {
								Ammo = currentWeapon.Ammo - (currentWeapon.Config.AmmoPerShot or 1),
								StoredAmmo = currentWeapon.StoredAmmo,
							})
						end)
					end

					if currentWeapon.Config.StaminaUsed and weaponMult > 0 then
						local staminaCooldown = currentWeapon.Config.StaminaCooldown
						local staminaCooldownMultiplier
						if currentWeapon.Config.IsMelee then
							if currentWeapon.DoingHeavy then
								staminaCooldown = nil
								staminaCooldownMultiplier = currentWeapon.Config.HeavyStaminaCooldownMultiplier
							else
								staminaCooldownMultiplier = currentWeapon.Config.StaminaCooldownMultiplier
							end
						end
						LocalPlayerController:DrainStamina(
							currentWeapon.Config.StaminaUsed * weaponMult + v12,
							staminaCooldown,
							staminaCooldownMultiplier
						)
					end
					if currentWeapon.Config.IsMelee then
						LocalPlayerController.BlockPressed = false
						WeaponController.SecondaryAttackDown = false
						currentWeapon.MeleeStart = os.clock()
						currentWeapon.Meleeing = true
						flag3 = false
					else
						WeaponController.AmmoChanged:Fire()
					end

					local now = os.clock()

					local v14 = currentWeapon.FireMode == "Semi-Auto" or currentWeapon.Config.PrimeAction
					local v15

					if currentWeapon.LastShot and not v14 then
						local sum2 = currentWeapon.LastShot + v10
						local elapsed = now - sum2
						if elapsed < v10 * 0.5 then
							v15 = sum2
						else
							v15 = now
						end
					else
						v15 = now
					end
					currentWeapon.LastShot = v15 + (currentWeapon.DoingHeavy and heavyDelayPerShot - v10 or 0)

					if DualWield:IsActive() and not WeaponController:IsDualWieldAutoMode() then
						WeaponController:DualWieldAlternate()
					end
					if currentWeapon.FireMode == "Burst" and not currentWeapon.Bursting then
						currentWeapon.Bursting = true
					end
					if currentWeapon.Bursting then
						if not currentWeapon.CurrentShot then
							currentWeapon.CurrentShot = 1
						end
						currentWeapon.CurrentShot += 1
						if currentWeapon.CurrentShot > currentWeapon.Config.BurstAmt then
							local product2 = (currentWeapon.Config.BurstDelay or 0) * v8
							currentWeapon.CurrentShot = 1
							currentWeapon.Bursting = false
							currentWeapon.LastShot = os.clock() + product2
							currentWeapon.MouseReleased = false
						end
					end
					if currentWeapon.FireMode == "Semi-Auto" or currentWeapon.Config.PrimeAction then
						currentWeapon.MouseReleased = false
					end
					if currentWeapon.Config.PrimeAction then
						currentWeapon.Priming = false
						if currentWeapon.Ammo > 0 or currentWeapon.Config.PrimeOnLastShot then
							currentWeapon.Primed = false
						end
					end
				end
			end
		elseif config.FireOnPress then
			currentWeapon.MouseReleased = currentWeapon.MouseReleased or not WeaponController.PrimaryAttackDown
		elseif os.clock() - (currentWeapon.FireMode == "Burst" and 0 or v10) >= (currentWeapon.LastShot or 0) then
			currentWeapon.MouseReleased = true
		end
		if not currentWeapon.Primed and not currentWeapon.Reloading then
			local pump = currentWeapon.Viewmodel.Animations.Pump
			if pump then
				pump.Priority = Enum.AnimationPriority.Action3
				local length = pump.Length
				local boltAnimationTime = currentWeapon.Config.BoltAnimationTime
				local ratio = length / (boltAnimationTime or v10)
				currentWeapon.Viewmodel:PlayAnimation("Pump", 0, 1, ratio * v7)
			end
			currentWeapon.Primed = true
			currentWeapon.LastShot = os.clock()
		end

		for _, activeWeapon in GetActiveWeapons() do -- inferred equivalent call
			activeWeapon.SecondaryAttackDown = WeaponController.SecondaryAttackDown
		end
		if
			currentWeapon.LoopSFX_Playing
			and (
				not WeaponController.PrimaryAttackDown
				or not v9
				or currentWeapon.Ammo <= 0
				or currentWeapon.Reloading
				or QuickSwap:IsActive()
			)
		then
			LoopSFX:Stop(currentWeapon)
		end
	end

	if DualWield:IsActive() then
		local weapons, v10 = DualWield:GetWeapons()
		local v11
		if currentWeapon == weapons and v10 then
			v11 = v10
		elseif currentWeapon == v10 and weapons then
			v11 = weapons
		end

		if v11 and v11.Reloading then
			local skill_ReloadSpeedMult = game.Players.LocalPlayer:GetAttribute("Skill_ReloadSpeedMult") or 1
			local reloadSpeedMult = 1
			if SkillTreeData and SkillTreeData.ReloadSpeedMult then
				reloadSpeedMult = Fusion2.peek(SkillTreeData.ReloadSpeedMult)
			end
			local product = skill_ReloadSpeedMult * reloadSpeedMult

			if v11.ReloadingTime then
				v11.ReloadingTime -= p

				if v11.ReloadingTime <= 0 then
					v11.ReloadingTime = 0

					if v11.Config.UsesLoadLoop then
						if v11.LoopStage == 1 then
							v11.LoopStage = 2
							v11.IncreasedAmmo = true
						end
						if v11.LoopStage == 2 then
							if v11.StoredAmmo <= 0 or v11.Ammo >= v11.Config.Ammo then
								v11.LoopStage = 3
							end
							if v11.IncreasedAmmo then
								if v11.LoopStage == 2 then
									local loadLoop = v11.Viewmodel.Animations.LoadLoop
									if loadLoop then
										loadLoop.Priority = Enum.AnimationPriority.Action4
										local length = loadLoop.Length
										local ratio = length / (v11.Config.InsertAnimationTime or v11.Config.InsertTime)
										v11.Viewmodel:PlayAnimation("LoadLoop", 0, 1, ratio * v7 / product)
									end
									v11.ReloadingTime = v11.Config.IncrAmmoCountTime * v8 * product
									v11.IncreasedAmmo = false
								end
							elseif v11.LoopStage == 2 then
								local ammoPerLoad = v11.Config.AmmoPerLoad or 1
								if ammoPerLoad > v11.StoredAmmo then
									ammoPerLoad = v11.StoredAmmo
								end
								if ammoPerLoad + v11.Ammo > v11.Config.Ammo then
									v11.Ammo = v11.Config.Ammo
								else
									v11.Ammo += ammoPerLoad
								end
								v11.StoredAmmo -= ammoPerLoad
								WeaponController.AmmoChanged:Fire()
								v11.ReloadingTime = (v11.Config.InsertTime - v11.Config.IncrAmmoCountTime)
									* v8
									* product
								v11.IncreasedAmmo = true
							end
						end

						if v11.LoopStage == 3 then
							v11.Viewmodel:StopAnimation("LoadLoop")
							v11.Viewmodel:StopAnimation("LoadIdle")
							v11.Viewmodel:StopAnimation("LoadStart")
							v11.Viewmodel:StopAnimation("LoadStartEmpty")
							local loadStop = v11.Viewmodel.Animations.LoadStop
							if loadStop then
								local length = loadStop.Length
								local ratio = length / (v11.Config.LoadStopAnimationTime or v11.Config.LoadStartTime)
								v11.Viewmodel:PlayAnimation("LoadStop", 0, 1, ratio * v7 / product)
							end
							v11.LoopStage = 4
						end
						if not v11.Reloaded and v11.LoopStage == 4 then
							v11.Reloading = false
							v11.Reloaded = true
							v11.CancelReload = false
							WeaponController:DualWieldReloadComplete(v11)
						end
					elseif not v11.Reloaded then
						v11.Reloading = false
						if v11.newAmmo then
							v11.Ammo = v11.newAmmo[1]
							v11.StoredAmmo = v11.newAmmo[2]
							WeaponController.AmmoChanged:Fire()
							v11.newAmmo = nil
						end
						v11.Reloaded = true
						v11:ReloadFinished()
						WeaponController:DualWieldReloadComplete(v11)
					end
				end
			end

			if v11.Ammo <= 0 and not v11.Reloading and v11.StoredAmmo > 0 then
				WeaponController:DualWieldAutoReload(v11)
			end
		end
	end
end

function Lerp(shootingInaccuracy, alpha, t)
	return shootingInaccuracy * (1 - t) + alpha * t
end

function removeWeapons()
	if currentWeapon then
		currentWeapon:ForceUnequip()
		UnequipWeapon()
		slot = nil
		WeaponController.EquippedSlot:Fire(nil)
	end

	for k, instance in inventory do
		ViewmodelManager:Unequip(instance)
		instance:Destroy()
		inventory[k] = nil
	end

	table.clear(entries)

	slot2 = nil
	v5 = nil
	state.X = 0
	state.Y = 0
	v3 = nil
	v4 = nil
	slot = nil
	v = false
	WeaponController._swapToken = nil
end

local list2 = {}
local function addToWeaponEventQueue(fn)
	table.insert(list2, fn)
	if #list2 == 1 then
		repeat
			local success, result = xpcall(list2[1], debug.traceback)
			if not success then
				warn("[WeaponController] Weapon event failed:", result)
			end
			table.remove(list2, 1)
		until #list2 == 0
	end
end

FrameworkEvents.UpdateAmmo:SetClientListener(function(items)
	addToWeaponEventQueue(function()
		for k, item in items do
			local entry = inventory[tonumber(k)]
			if entry then
				for k2, v in item do
					entry[k2] = v
				end

				entry.newAmmo = nil
				entry.ServerFinishedReload = false
			end
		end
		WeaponController.AmmoChanged:Fire()
	end)
end)

game.Players.LocalPlayer.CharacterRemoving:Connect(function()
	removeWeapons()
	LocalPlayerController:UpdateInventory({})
	WeaponController.InventoryChanged:Fire({})
end)

FrameworkEvents.SetLoadout:SetClientListener(function(list)
	addToWeaponEventQueue(function()
		for _, v in inventory do
			if v.Config.Reset then
				v.Config:Reset(v)
			end
		end

		local v, slot3 = unpack(list)
		removeWeapons()

		for slot4, v7 in v do
			local weapon = Weapon.new(v7.id, v7.mods)
			weapon.Slot = slot4
			weapon.Viewmodel.ConfigLoaded:Once(function()
				weapon.FireMode = weapon.Config.FireMode and weapon.Config.FireMode[weapon.SelFireMode]
				WeaponController.FireModeChanged:Fire()
			end)

			inventory[slot4] = weapon
			inventory[slot4].Slot = slot4
			inventory[slot4].Ammo = v7.ammo and (v7.ammo[1] or 0)
			inventory[slot4].StoredAmmo = v7.ammo and (v7.ammo[2] or 0)
			inventory[slot4].HotbarSlot = tonumber(v7.hbslot) or 4

			if not entries[weapon.HotbarSlot] then
				entries[weapon.HotbarSlot] = {}
			end

			table.insert(entries[weapon.HotbarSlot], weapon)

			if weapon.Config.IsMelee then
				slot2 = slot4
			end
			if weapon.Config.IsAPistol then
				v5 = slot4
			end

			if weapon.Config.Shooting_Start then
				LoopSFX:Init(weapon)
			end
		end

		v3 = nil

		LocalPlayerController:UpdateInventory(inventory)
		WeaponController.InventoryChanged:Fire(inventory)

		if slot3 then
			for x, entry in entries do
				for y, v7 in entry do
					if v7.Slot == slot3 then
						state.X = x
						state.Y = y
					end
				end
			end
			v3 = slot3
			slot = slot3
			v4 = tonumber(slot3)
			WeaponController.EquippedSlot:Fire(slot)
			SwapWeapon(slot3, true)
		end
	end)
end)

LocalPlayerController.States:GetPropertyChangedSignal("IsDead"):Connect(function(flag: boolean)
	if not flag then
		return
	end
	if currentWeapon then
		currentWeapon:ForceUnequip()
		UnequipWeapon()
		slot = nil
		WeaponController.EquippedSlot:Fire(nil)
	end
end)

initializeModules()

RunService:BindToRenderStep("WeaponController", priority, WeaponStepped)

WeaponController:SetInputMethod(BindUtil.getInputMethod())

workspace:SetAttribute("DebugMelee", peek(Settings.Graphics.ShowMeleeHitboxes))

function WeaponController:RequestLoadout()
	local requestLoadout = FrameworkEvents.RequestLoadout
	requestLoadout:Call():After(function(flag, list)
		if not flag or not list then
			return
		end

		addToWeaponEventQueue(function()
			for _, v in inventory do
				if v.Config.Reset then
					v.Config:Reset(v)
				end
			end

			local v, slot3 = unpack(list)
			removeWeapons()

			for slot4, v7 in v do
				local weapon = Weapon.new(v7.id, v7.mods)
				weapon.Slot = slot4
				weapon.Viewmodel.ConfigLoaded:Once(function()
					weapon.FireMode = weapon.Config.FireMode and weapon.Config.FireMode[weapon.SelFireMode]
					WeaponController.FireModeChanged:Fire()
				end)

				inventory[slot4] = weapon
				inventory[slot4].Slot = slot4
				inventory[slot4].Ammo = v7.ammo and (v7.ammo[1] or 0)
				inventory[slot4].StoredAmmo = v7.ammo and (v7.ammo[2] or 0)
				inventory[slot4].HotbarSlot = tonumber(v7.hbslot) or 4

				if not entries[weapon.HotbarSlot] then
					entries[weapon.HotbarSlot] = {}
				end

				table.insert(entries[weapon.HotbarSlot], weapon)

				if weapon.Config.IsMelee then
					slot2 = slot4
				end
				if weapon.Config.IsAPistol then
					v5 = slot4
				end

				if weapon.Config.Shooting_Start then
					LoopSFX:Init(weapon)
				end
			end

			v3 = nil

			LocalPlayerController:UpdateInventory(inventory)
			WeaponController.InventoryChanged:Fire(inventory)

			if slot3 then
				for x, entry in entries do
					for y, v7 in entry do
						if v7.Slot == slot3 then
							state.X = x
							state.Y = y
						end
					end
				end
				v3 = slot3
				slot = slot3
				v4 = tonumber(slot3)
				WeaponController.EquippedSlot:Fire(slot)
				SwapWeapon(slot3, true)
			end
		end)
	end)
end

return WeaponController