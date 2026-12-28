local OffHand = {}

local debounce = false
local item
local primaryWeapon

local inventory
local currentWeaponGetter
local ammoChangedSignal
local quickSwapModule
local dualWieldModule
local setSwappingDisabled
local lpc

local ViewmodelManager
local FakeArmUtil
local PlayerHandler
local OffHandUse

local OffHandChecks = require("./OffHandChecks")

local function lazyLoad()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	if not OffHandUse then
		local FrameworkEvents = require(ReplicatedStorage.common.RedEvents.Framework.FrameworkEvents)
		OffHandUse = FrameworkEvents.OffHandUse
	end

	if ViewmodelManager then return end

	local parent = script.Parent.Parent.Parent
	local classes = parent.Parent:WaitForChild("Classes")

	ViewmodelManager = require(parent.ViewmodelManager)
	FakeArmUtil = require(classes.Viewmodel.ViewmodelUtils.FakeArmUtil)
	PlayerHandler = require(ReplicatedStorage.common:WaitForChild("PlayerHandler"))
end

function OffHand:Init(data)
	inventory = data.Inventory
	currentWeaponGetter = data.CurrentWeaponGetter
	ammoChangedSignal = data.AmmoChangedSignal
	quickSwapModule = data.QuickSwapModule
	dualWieldModule = data.DualWieldModule
	setSwappingDisabled = data.SetSwappingDisabled
	lpc = data.LPC
end

function OffHand:IsActive()
	return debounce
end

function OffHand:GetItem()
	return item
end

function OffHand:GetPrimaryWeapon()
	return primaryWeapon
end

function OffHand:UseItem(key): boolean
	if debounce then
		return false
	end

	if dualWieldModule and dualWieldModule:IsActive() then
		return false
	end

	local entry = inventory[key]
	local currentWeaponGetter2 = currentWeaponGetter()

	local canUseItem = OffHandChecks.CanUseItem(entry, currentWeaponGetter2)
	if not canUseItem then
		return false
	end

	local canUseWithCurrentWeapon = OffHandChecks.CanUseWithCurrentWeapon(currentWeaponGetter2)
	if not canUseWithCurrentWeapon then
		return false
	end

	lazyLoad()

	if quickSwapModule and quickSwapModule:IsActive() then
		quickSwapModule:Complete()

		currentWeaponGetter2 = currentWeaponGetter()
	end

	primaryWeapon = currentWeaponGetter2
	item = entry
	debounce = true

	if setSwappingDisabled then
		setSwappingDisabled(true)
	end

	if primaryWeapon then
		if primaryWeapon.Viewmodel then
			primaryWeapon.Viewmodel.ForceOneHanded = true
			primaryWeapon.Viewmodel.RightArmOnly = true
		end
		ViewmodelManager:SetArmRequest(primaryWeapon, "Right")
	end

	item.IsDualWieldLeft = true

	item.IsEquipped = true

	if item.Viewmodel then
		item.Viewmodel.LeftArmOnly = true

		item.Viewmodel:SetEnabled(true)
	end

	ViewmodelManager:Equip(item, "Left", 20)

	if item.Viewmodel and item.Viewmodel.Model then
		FakeArmUtil:SetArmOwner("Left", item.Viewmodel.Model)
	end

	task.delay(0.1, function()
		if setSwappingDisabled and debounce then
			setSwappingDisabled(false)
		end
	end)

	ammoChangedSignal:Fire(true)

	if lpc then
		lpc.States.OffHandActive = true
	end
	local playerState = PlayerHandler:GetPlayerState(game.Players.LocalPlayer)
	if playerState then
		playerState.OffHandActive = true
		playerState.OffHandEquipped = item.Config.WeaponId or item.Name or false
		playerState.OffHandWepId = item.WepId or false
	end

	if item.Config.Use then
		if OffHandUse and item.WepId then
			OffHandUse:FireServer({ WepId = item.WepId })
		end

		task.defer(function()
			item.Config.Use(item.Config, item)
		end)
	end

	return true
end

function OffHand:Cancel(): boolean
	if not debounce then
		return false
	end

	lazyLoad()

	if setSwappingDisabled then
		setSwappingDisabled(false)
	end

	if item then
		local result = false
		if item.Config.CancelPreActivation then
			result = item.Config.CancelPreActivation(item.Config, item)
		end

		item.IsDualWieldLeft = false
		item.IsEquipped = false

		if item.Viewmodel then
			item.Viewmodel.LeftArmOnly = false
			item.Viewmodel.ForceOneHanded = false
			item.Viewmodel:SetEnabled(false)
		end
		ViewmodelManager:Unequip(item)
		item = nil
	end

	if primaryWeapon then
		if primaryWeapon.Viewmodel then
			primaryWeapon.Viewmodel.ForceOneHanded = false
			primaryWeapon.Viewmodel.RightArmOnly = false

			FakeArmUtil:SetArmOwner("Left", primaryWeapon.Viewmodel.Model)
		end
		ViewmodelManager:SetArmRequest(primaryWeapon, "Both")
	end

	debounce = false
	primaryWeapon = nil

	if lpc then
		lpc.States.OffHandActive = false
	end
	local playerState = PlayerHandler:GetPlayerState(game.Players.LocalPlayer)
	if playerState then
		playerState.OffHandActive = false
		playerState.OffHandEquipped = false
		playerState.OffHandWepId = false
	end

	ammoChangedSignal:Fire(true)

	return true
end

function OffHand:Complete()
	return self:Cancel()
end

function OffHand:Cleanup()
	if not debounce then
		return
	end

	lazyLoad()

	if setSwappingDisabled then
		setSwappingDisabled(false)
	end

	if item then
		item.IsDualWieldLeft = false
		item.IsEquipped = false

		if item.Viewmodel then
			item.Viewmodel.LeftArmOnly = false
			item.Viewmodel.ForceOneHanded = false
			item.Viewmodel:SetEnabled(false)
		end
		ViewmodelManager:Unequip(item)
	end
	if primaryWeapon and primaryWeapon.Viewmodel then
		primaryWeapon.Viewmodel.ForceOneHanded = false
		primaryWeapon.Viewmodel.RightArmOnly = false
	end

	debounce = false
	item = nil
	primaryWeapon = nil

	if lpc then
		lpc.States.OffHandActive = false
	end
	local playerState = PlayerHandler:GetPlayerState(game.Players.LocalPlayer)
	if playerState then
		playerState.OffHandActive = false
		playerState.OffHandEquipped = false
		playerState.OffHandWepId = false
	end
end

return OffHand