local QuickSwap = {}

local isActive = false
local currentWeapon
local primarySlot
local weaponId
local currentWeapon2

local v

local lpc
local inventory
local currentWeaponGetter
local currentWeaponSetter
local equippedEvent
local weaponEquippedSignal
local ammoChangedSignal
local offHand

local SharedSprings
local FakeArmUtil
local ViewmodelManager
local PointRotationUtil
local RecoilUtil
local BobbingUtil
local PlayerHandler
local LoopSFX
local Fusion
local SkillTreeData

local function lazyLoad()
	if SharedSprings then return end

	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local parent = script.Parent.Parent.Parent
	local classes = parent.Parent:WaitForChild("Classes")
	local Shared = parent.Parent:WaitForChild("Shared")
	local utils = parent.Parent:WaitForChild("Utils")

	SharedSprings = require(Shared:WaitForChild("SharedSprings"))
	FakeArmUtil = require(classes.Viewmodel.ViewmodelUtils.FakeArmUtil)
	ViewmodelManager = require(parent.ViewmodelManager)
	PointRotationUtil = require(classes.Viewmodel.ViewmodelUtils.PointRotationUtil)
	RecoilUtil = require(classes.Viewmodel.ViewmodelUtils.RecoilUtil)
	BobbingUtil = require(utils.BobbingUtil)
	PlayerHandler = require(ReplicatedStorage.common:WaitForChild("PlayerHandler"))
	LoopSFX = require(script.Parent:WaitForChild("LoopSFX"))
	Fusion = require(ReplicatedStorage.Packages.Fusion)
	SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
end

function QuickSwap:Init(data)
	lpc = data.LPC
	inventory = data.Inventory
	currentWeaponGetter = data.CurrentWeaponGetter
	currentWeaponSetter = data.CurrentWeaponSetter
	equippedEvent = data.EquippedEvent
	weaponEquippedSignal = data.WeaponEquippedSignal
	ammoChangedSignal = data.AmmoChangedSignal
	offHand = data.OffHand
end

function QuickSwap:IsActive()
	return isActive
end

function QuickSwap:GetPrimaryWeapon()
	return currentWeapon
end

function QuickSwap:GetPrimarySlot()
	return primarySlot
end

function QuickSwap:GetSecondaryWeapon()
	return currentWeapon2
end

function QuickSwap:Start(key): boolean
	lazyLoad()

	local hasQuickDraw = false
	if SkillTreeData and SkillTreeData.HasQuickDraw then
		hasQuickDraw = Fusion.peek(SkillTreeData.HasQuickDraw)
	end
	if not hasQuickDraw then
		return false
	end

	if offHand and offHand:IsActive() then
		offHand:Cancel()
	end

	local currentWeaponGetter2 = currentWeaponGetter()

	if not currentWeaponGetter2 or not inventory[key] then
		return false
	end

	local entry = inventory[key]

	if entry.Config.IsMelee or entry == currentWeaponGetter2 then
		return false
	end

	if currentWeaponGetter2.Config.IsMelee then
		return false
	end

	if currentWeaponGetter2.Config.IsDualWieldedWeapon then
		return false
	end

	if entry.Config.IsDualWieldedWeapon then
		return false
	end

	if currentWeaponGetter2.Config.IsTwoHandedAbility then
		return false
	end

	for _, v2 in inventory do
		if v2.Config and v2.Config.IsTwoHandedAbility and v2.Config.IsActivating and v2.Config:IsActivating() then
			return false
		end
	end

	if entry.Reloading then
		return false
	end

	if currentWeaponGetter2.LoopSFX_Playing then
		LoopSFX:Stop(currentWeaponGetter2)
	end

	if currentWeaponGetter2.Reloading then
		local timePosition
		local text
		local speed
		if currentWeaponGetter2.Viewmodel and currentWeaponGetter2.Viewmodel.Animations then
			local animations = currentWeaponGetter2.Viewmodel.Animations
			if animations.Reload and animations.Reload.IsPlaying then
				timePosition = animations.Reload.TimePosition
				speed = animations.Reload.Speed
				text = "Reload"
			elseif animations.ReloadEmpty and animations.ReloadEmpty.IsPlaying then
				timePosition = animations.ReloadEmpty.TimePosition
				speed = animations.ReloadEmpty.Speed
				text = "ReloadEmpty"
			elseif animations.LoadStart and animations.LoadStart.IsPlaying then
				timePosition = animations.LoadStart.TimePosition
				speed = animations.LoadStart.Speed
				text = "LoadStart"
			elseif animations.LoadStartEmpty and animations.LoadStartEmpty.IsPlaying then
				timePosition = animations.LoadStartEmpty.TimePosition
				speed = animations.LoadStartEmpty.Speed
				text = "LoadStartEmpty"
			elseif animations.LoadLoop and animations.LoadLoop.IsPlaying then
				timePosition = animations.LoadLoop.TimePosition
				speed = animations.LoadLoop.Speed
				text = "LoadLoop"
			elseif animations.LoadIdle and animations.LoadIdle.IsPlaying then
				timePosition = animations.LoadIdle.TimePosition
				speed = animations.LoadIdle.Speed
				text = "LoadIdle"
			end
		end

		v = {
			ReloadingTime = currentWeaponGetter2.ReloadingTime,
			LoopStage = currentWeaponGetter2.LoopStage,
			IncreasedAmmo = currentWeaponGetter2.IncreasedAmmo,
			Reloaded = currentWeaponGetter2.Reloaded,
			AnimTimePosition = timePosition,
			AnimName = text,
			AnimSpeed = speed,
		}

		if currentWeaponGetter2.Viewmodel then
			currentWeaponGetter2.Viewmodel:StopAnimation("Reload", 0)
			currentWeaponGetter2.Viewmodel:StopAnimation("ReloadEmpty", 0)
			currentWeaponGetter2.Viewmodel:StopAnimation("LoadStart", 0)
			currentWeaponGetter2.Viewmodel:StopAnimation("LoadStartEmpty", 0)
			currentWeaponGetter2.Viewmodel:StopAnimation("LoadLoop", 0)
			currentWeaponGetter2.Viewmodel:StopAnimation("LoadIdle", 0)
			currentWeaponGetter2.Viewmodel:StopAnimation("LoadStop", 0)
		end

		currentWeaponGetter2.ReloadPaused = true
		currentWeaponGetter2.PausedReloadingTime = currentWeaponGetter2.ReloadingTime
		currentWeaponGetter2.PausedLoopStage = currentWeaponGetter2.LoopStage
		currentWeaponGetter2.PausedIncreasedAmmo = currentWeaponGetter2.IncreasedAmmo
		currentWeaponGetter2.PausedReloaded = currentWeaponGetter2.Reloaded
		currentWeaponGetter2.PausedAnimName = text
		currentWeaponGetter2.PausedAnimTimePosition = timePosition
		currentWeaponGetter2.PausedAnimSpeed = speed
		currentWeaponGetter2.ReloadingTime = nil
	else
		v = nil
	end

	currentWeapon = currentWeaponGetter2

	primarySlot = nil
	for k, v2 in inventory do
		if v2 == currentWeaponGetter2 then
			primarySlot = k
			break
		end
	end
	if not primarySlot then
		return false
	end
	weaponId = currentWeaponGetter2.WeaponId
	currentWeapon2 = entry
	isActive = true

	if currentWeapon.Viewmodel then
		currentWeapon.Viewmodel.ForceLoweredPosition = true
	end

	if currentWeapon2.Viewmodel then
		currentWeapon2.Viewmodel.RightArmOnly = true
		currentWeapon2.Viewmodel.ForceOneHanded = true
	end

	local quickSwapDrawBonus = currentWeapon2.Config.QuickSwapDrawBonus or 1.5
	local swapSpeedMult = Fusion.peek(SkillTreeData.SwapSpeedMult)

	local quickSwapBonus = quickSwapDrawBonus * swapSpeedMult * 3

	currentWeapon2.QuickDrawActive = true
	currentWeapon2.QuickSwapBonus = quickSwapBonus
	currentWeapon2.QuickEquip = true

	currentWeapon2:Equip()

	ViewmodelManager:Equip(currentWeapon2, "Right", 20)

	currentWeaponSetter(currentWeapon2)
	lpc.CurrentWeapon = currentWeapon2
	lpc:UpdateCurrentWeapon()

	equippedEvent:FireServer(key)
	weaponEquippedSignal:Fire(currentWeapon2)
	ammoChangedSignal:Fire(true)

	lpc.States.QuickSwapActive = true
	local playerState = PlayerHandler:GetPlayerState(game.Players.LocalPlayer)
	if playerState then
		playerState.QuickSwapActive = true
		playerState.SecondaryEquipped = currentWeapon.WeaponId or false
		playerState.SecondaryWepId = currentWeapon.WepId or false
	end

	return true
end

function QuickSwap:Complete(): boolean
	if not isActive then
		return false
	end

	lazyLoad()

	v = nil

	if currentWeapon and currentWeapon.Viewmodel then
		currentWeapon.Viewmodel.ForceLoweredPosition = false
	end

	if currentWeapon2 and currentWeapon2.Viewmodel then
		FakeArmUtil:SetArmOwner("Left", currentWeapon2.Viewmodel.Model)
	end

	if currentWeapon then
		ViewmodelManager:Unequip(currentWeapon)
		currentWeapon:ForceUnequip()
	end

	local currentWeaponGetter2 = currentWeaponGetter()
	if currentWeapon2 and currentWeaponGetter2 == currentWeapon2 then
		ViewmodelManager:SetArmRequest(currentWeapon2, "Both")
		ViewmodelManager:SetPriority(currentWeapon2, 10)

		if currentWeapon2.Viewmodel then
			currentWeapon2.Viewmodel.ForceOneHanded = false
			currentWeapon2.Viewmodel.RightArmOnly = false
		end

		currentWeapon2.QuickDrawActive = nil
	end

	isActive = false
	currentWeapon = nil
	primarySlot = nil
	weaponId = nil
	currentWeapon2 = nil

	lpc.States.QuickSwapActive = false
	local playerState = PlayerHandler:GetPlayerState(game.Players.LocalPlayer)
	if playerState then
		playerState.QuickSwapActive = false
		playerState.SecondaryEquipped = false
		playerState.SecondaryWepId = false
	end

	return true
end

function QuickSwap:Cancel(flag: boolean?): boolean
	if not isActive then
		return false
	end

	lazyLoad()

	local v2 = flag
	if v2 == nil and currentWeapon2 then
		local quickSwapHolsterSpeed = currentWeapon2.Config.QuickSwapHolsterSpeed
		v2 = quickSwapHolsterSpeed and quickSwapHolsterSpeed > 0
	end

	if currentWeapon2 and currentWeapon2.Viewmodel then
		currentWeapon2.Viewmodel.ForceOneHanded = false
		currentWeapon2.Viewmodel.RightArmOnly = false
	end

	if currentWeapon2 then
		currentWeapon2.QuickDrawActive = nil
	end

	if currentWeapon2 then
		ViewmodelManager:Unequip(currentWeapon2)
		if v2 then
			local quickSwapHolsterSpeed = currentWeapon2.Config.QuickSwapHolsterSpeed or 2
			currentWeapon2.QuickSwapHolster = quickSwapHolsterSpeed
			task.spawn(function()
				local currentWeapon = currentWeapon2
				if currentWeapon then
					SharedSprings.EquipSpring.Target = 1.5
					SharedSprings.EquipSpring.Speed = 12 * quickSwapHolsterSpeed
					task.wait(0.15 / quickSwapHolsterSpeed)
					if currentWeapon.Viewmodel then
						currentWeapon:ForceUnequip()
					end
				end
			end)
		else
			currentWeapon2:ForceUnequip()
		end
	end

	if currentWeapon then
		if currentWeapon.Viewmodel then
			currentWeapon.Viewmodel.ForceLoweredPosition = false
			FakeArmUtil:Show(currentWeapon.Viewmodel.Model)
			PointRotationUtil.NewWeapon(currentWeapon.Viewmodel)
			RecoilUtil.CurrentWeapon = currentWeapon
			BobbingUtil.CurrentWeapon = currentWeapon
		end

		currentWeaponSetter(currentWeapon)
		lpc.CurrentWeapon = currentWeapon
		lpc:UpdateCurrentWeapon()

		if v and currentWeapon.ReloadPaused then
			currentWeapon.ReloadPaused = nil

			local pausedReloadingTime = currentWeapon.PausedReloadingTime or v.ReloadingTime
			currentWeapon.PausedReloadingTime = nil
			currentWeapon.LoopStage = v.LoopStage
			currentWeapon.IncreasedAmmo = v.IncreasedAmmo
			currentWeapon.Reloaded = v.Reloaded

			local reloadFocusActive = currentWeapon.ReloadFocusActive or false
			local reloadFocusActive2 = if lpc.FocusEnabled then true else false
			local v3 = 1
			if reloadFocusActive ~= reloadFocusActive2 then
				v3 = if reloadFocusActive2 then 0.5 else 2
				currentWeapon.ReloadFocusActive = reloadFocusActive2
				if currentWeapon.ReloadCancelTime then
					currentWeapon.ReloadCancelTime *= v3
				end
			end
			currentWeapon.ReloadingTime = pausedReloadingTime * v3

			if currentWeapon.Viewmodel and v.AnimName then
				local product = (v.AnimSpeed or 1) * (1 / v3)
				currentWeapon.Viewmodel:PlayAnimation(v.AnimName, 0, 1, product)
				local animation = currentWeapon.Viewmodel.Animations[v.AnimName]
				if animation and v.AnimTimePosition then
					animation.TimePosition = v.AnimTimePosition
				end
			end

			v = nil
		end

		weaponEquippedSignal:Fire(currentWeapon)
		ammoChangedSignal:Fire(true)
	end

	if primarySlot then
		equippedEvent:FireServer(primarySlot)
	end

	isActive = false
	currentWeapon = nil
	primarySlot = nil
	weaponId = nil
	currentWeapon2 = nil
	v = nil

	lpc.States.QuickSwapActive = false
	local playerState = PlayerHandler:GetPlayerState(game.Players.LocalPlayer)
	if playerState then
		playerState.QuickSwapActive = false
		playerState.SecondaryEquipped = false
		playerState.SecondaryWepId = false
	end

	return true
end

function QuickSwap:Cleanup()
	if not isActive then
		return
	end

	lazyLoad()

	if currentWeapon then
		if currentWeapon.Viewmodel then
			currentWeapon.Viewmodel.ForceLoweredPosition = false
		end
		ViewmodelManager:Unequip(currentWeapon)
	end
	v = nil
	if currentWeapon2 then
		if currentWeapon2.Viewmodel then
			currentWeapon2.Viewmodel.ForceOneHanded = false
			currentWeapon2.Viewmodel.RightArmOnly = false
		end
		currentWeapon2.QuickDrawActive = nil
		ViewmodelManager:Unequip(currentWeapon2)
	end
	isActive = false
	currentWeapon = nil
	currentWeapon2 = nil
end

function QuickSwap:ResumePausedReload(state): boolean
	if not state or not state.ReloadPaused then
		return false
	end

	state.ReloadPaused = nil
	state.Reloading = true
	state.LoopStage = state.PausedLoopStage
	state.IncreasedAmmo = state.PausedIncreasedAmmo
	state.Reloaded = state.PausedReloaded

	local reloadFocusActive = state.ReloadFocusActive or false
	local reloadFocusActive2 = if lpc.FocusEnabled then true else false
	local v = 1
	if reloadFocusActive ~= reloadFocusActive2 then
		v = if reloadFocusActive2 then 0.5 else 2
		state.ReloadFocusActive = reloadFocusActive2
		if state.ReloadCancelTime then
			state.ReloadCancelTime *= v
		end
	end
	state.ReloadingTime = (state.PausedReloadingTime or 0) * v

	state.PausedReloadingTime = nil
	state.PausedLoopStage = nil
	state.PausedIncreasedAmmo = nil
	state.PausedReloaded = nil

	if state.Viewmodel and state.PausedAnimName then
		local product = (state.PausedAnimSpeed or 1) * (1 / v)
		state.Viewmodel:PlayAnimation(state.PausedAnimName, 0, 1, product)
		local animation = state.Viewmodel.Animations[state.PausedAnimName]
		if animation and state.PausedAnimTimePosition then
			animation.TimePosition = state.PausedAnimTimePosition
		end
	end

	state.PausedAnimName = nil
	state.PausedAnimTimePosition = nil
	state.PausedAnimSpeed = nil

	return true
end

return QuickSwap