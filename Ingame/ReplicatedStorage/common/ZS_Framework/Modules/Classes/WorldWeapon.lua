local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local common = ReplicatedStorage.common
local sharedResources = ReplicatedStorage.common.SharedResources
local Shared = script.Parent.Parent:WaitForChild("Shared")
local Utils = script.Parent.Parent.Utils
local CurrentCamera = workspace.CurrentCamera

local ItemData = require(common:WaitForChild("ItemData"))
local WorldViewmodel = require(script.Parent:WaitForChild("WorldViewmodel"))
local WepConfig = require(common:WaitForChild("WepConfig"))
local BulletUtil = require(Utils:WaitForChild("BulletUtil"))
local SoundUtil = require(Utils:WaitForChild("SoundUtil"))
local SlashTrailUtil = require(Utils:WaitForChild("SlashTrailUtil"))
local MeleeTiming = require(Utils:WaitForChild("MeleeTiming"))
local AttachmentsRoot = require(sharedResources.Attachments.AttachmentSystem.AttachmentsRoot)
local Settings = require("@game/ReplicatedStorage/common/Settings")
local peek = require(game:GetService("ReplicatedStorage").Packages.Fusion).peek

local function isInView(worldPosition: Vector3, p: number): boolean
	local lookVector = CurrentCamera.CFrame.LookVector
	local offset = worldPosition - CurrentCamera.CFrame.Position

	local v = CurrentCamera.FieldOfView + 2
	local angle = math.floor(math.deg(offset.Unit:Angle(lookVector)))

	if v >= angle then
		local offset2 = game.Players.LocalPlayer.Character
			and game.Players.LocalPlayer.Character.PrimaryPart
			and worldPosition - game.Players.LocalPlayer.Character.PrimaryPart.Position
			or offset
		local vector3 = Vector3.new(offset2.X, 0, offset2.Z)
		local magnitude = vector3.Magnitude

		return magnitude <= p
	end

	return false
end

local function playSlashTrails(state, flag: boolean, value: number)
	state.SlashTrailSwing = (state.SlashTrailSwing or 0) + 1
	local slashTrailSwing = state.SlashTrailSwing
	SlashTrailUtil.SetEnabled(state.Viewmodel.SlashTrails, false)

	local v = flag and "HeavySwing" or state.PreviouslyPlayed
	local swingWindow, duration = MeleeTiming.GetSwingWindow(state.Config, flag, v, value)
	if duration <= 0 then
		return
	end

	task.delay(swingWindow, function()
		if state.SlashTrailSwing == slashTrailSwing and not state.IsDestroyed then
			SlashTrailUtil.SetEnabled(state.Viewmodel.SlashTrails, true)
		end
	end)
	task.delay(duration, function()
		if state.SlashTrailSwing == slashTrailSwing then
			SlashTrailUtil.SetEnabled(state.Viewmodel.SlashTrails, false)
		end
	end)
end

local function stopSlashTrails(state) -- 2 equivalent calls inferred from this helper
	state.SlashTrailSwing = (state.SlashTrailSwing or 0) + 1
	SlashTrailUtil.SetEnabled(state.Viewmodel.SlashTrails, false)
end

local WorldWeapon = {}
WorldWeapon.__index = WorldWeapon

function WorldWeapon.new(p: string, p2, p3, owner)
	local itemId = ItemData:GetItemIdFromName(p) or p
	local weaponConfig = WepConfig:GetWeaponConfig(itemId)

	if not weaponConfig then
		warn("[Weapon] Could not get weapon config of " .. p)
		return nil
	end

	local weaponData = ItemData.List[itemId] or {
		Name = weaponConfig.WeaponName or "NO NAME",
		Rarity = weaponConfig.Rarity or "Stock",
	}

	local self = {}
	self.Owner = owner
	self.WeaponId = itemId or weaponConfig.WeaponId
	self.Config = deepCopy(weaponConfig)
	self.WeaponData = weaponData

	self.Mods = AttachmentsRoot.new(self.Config, p3)

	self.Ammo = 1
	self.StoredAmmo = 1

	self.Viewmodel = WorldViewmodel.new(p2, self)

	if self.Owner ~= Players.LocalPlayer then
		if self.Owner then
			self.Viewmodel.Model:SetAttribute("OwnerUserId", self.Owner.UserId)
		end
		CollectionService:AddTag(self.Viewmodel.Model, "WorldWeapon")
	end

	return setmetatable(self, WorldWeapon)
end

function WorldWeapon:Equip()
	if not self.LowPolyMode and self.Config.OnWorldEquipped then
		task.spawn(self.Config.OnWorldEquipped, self)
	end
	if not self.LowPolyMode and self.Config.CustomEquip then
		task.spawn(function()
			if not self.Viewmodel.Model then
				repeat
					task.wait()
				until self.IsDestroyed or self.Viewmodel.Model
			end
			if not self.IsDestroyed then
				self.Config.CustomEquip(
					self.Ammo,
					self.Viewmodel.Model,
					{ Ammo = self.Ammo, StoredAmmo = self.StoredAmmo },
					self.Holder or false
				)
			end
		end)
	end
end

function WorldWeapon:ForceUnequip() end

function WorldWeapon:Unequip() end

function WorldWeapon:Reload(flag: boolean?)
	if flag then
		self.Ammo = 0
	else
		self.Ammo = 1
	end
	if self.Viewmodel.Animations.Inspect then
		self.Viewmodel.Animations.Inspect:Stop()
	end
	if self.Viewmodel.Animations.Shoot then
		self.Viewmodel.Animations.Shoot:Stop()
	end
	if not self.LowPolyMode and self.Config.OnWeaponReload then
		self.Config.OnWeaponReload(self)
	end
	if flag and self.Viewmodel.Animations.ReloadEmpty then
		self.Viewmodel:PlayAnimation("ReloadEmpty", 0, 1, self.Config.EmptyReloadTimeScale or 1)
	elseif self.Config.UsesLoadLoop and not flag then
		local length = self.Viewmodel.Animations.LoadStart.Length
		local ratio = length / (self.Config.LoadStopAnimationTime or self.Config.LoadStartTime)
		self.Viewmodel:StopAnimation("Pump")
		self.Viewmodel:PlayAnimation("LoadStart", 0, 1, ratio)
		self.LoadingLoop = true
		task.delay(length, function()
			if not self.LoadingLoop then return end
			self.Viewmodel.Animations.LoadLoop.Looped = true
			local length = self.Viewmodel.Animations.LoadLoop.Length
			local ratio = length / (self.Config.InsertAnimationTime or self.Config.InsertTime)
			self.Viewmodel:PlayAnimation("LoadLoop", 0, 1, ratio)
		end)
	elseif self.Config.UsesLoadLoop and flag then
		local length = self.Viewmodel.Animations.LoadStop.Length
		local ratio = length / (self.Config.LoadStopAnimationTime or self.Config.LoadStartTime)
		self.Viewmodel:StopAnimation("LoadLoop")
		self.Viewmodel:PlayAnimation("LoadStop", 0, 1, ratio)
	else
		self.Viewmodel:PlayAnimation("Reload", 0, 1, self.Config.ReloadTimeScale or 1)
	end
end

function WorldWeapon:Charging()
	if not self.ChargeAttack then
		self.ChargeAttack = true

		local animations = self.Viewmodel.Animations
		if animations.Charge then
			animations.Charge.Priority = Enum.AnimationPriority.Action
		end
		if animations.ChargeIdle then
			animations.ChargeIdle.Looped = true
			animations.ChargeIdle.Priority = Enum.AnimationPriority.Movement
		end
		self.Viewmodel:PlayAnimation("Charge")
		self.Viewmodel:PlayAnimation("ChargeIdle")
	end
end

function WorldWeapon:Blocking()
	if not self.Block then
		self.Block = true
		self.Viewmodel:StopAnimation("Charge")
		self.Viewmodel:StopAnimation("ChargeIdle")
		self.Viewmodel:StopAnimation("HeavySwing")
		self.Viewmodel:StopAnimation("HeavySwing2")
		self.Viewmodel:StopAnimation("Swing1")
		self.Viewmodel:StopAnimation("Swing2")
		stopSlashTrails(self) -- inferred equivalent call

		self.Viewmodel:PlayAnimation("Block")
	end
end

function WorldWeapon:StopBlocking()
	if self.Block then
		self.Block = false
		self.Viewmodel:StopAnimation("Block")
	end
end

function WorldWeapon:Melee(flag: boolean, value: number?)
	local flag2 = flag == true
	local value2 = if type(value) == "number" and value > 0 then value else 1
	local animationScale = MeleeTiming.GetAnimationScale(self.Config, flag2, value2)

	self.ChargeAttack = false
	self.Viewmodel:StopAnimation("Charge")
	self.Viewmodel:StopAnimation("ChargeIdle")
	self.Viewmodel:StopAnimation("HeavySwing")
	self.Viewmodel:StopAnimation("HeavySwing2")
	self.Viewmodel:StopAnimation("Swing1")
	self.Viewmodel:StopAnimation("Swing2")
	self:StopBlocking()

	if flag then
		self.Viewmodel:PlayAnimation("HeavySwing", 0, 1, animationScale)
	else
		if self.SwingCombo then
			self.SwingCombo += 1
		else
			self.SwingCombo = 1
		end

		if self.PreviouslyPlayed then
			self.Viewmodel:StopAnimation(self.PreviouslyPlayed)
		end
		if self.SwingCombo and self.Viewmodel.Animations["Swing" .. self.SwingCombo] then
			self.Viewmodel:PlayAnimation("Swing" .. self.SwingCombo, 0.1, 1, animationScale)
			self.PreviouslyPlayed = "Swing" .. self.SwingCombo
		else
			self.SwingCombo = 1
			self.Viewmodel:PlayAnimation("Swing1", 0, 1, animationScale)
			self.PreviouslyPlayed = "Swing1"
		end
	end

	if self.Config.IsMelee then
		playSlashTrails(self, flag2, value2)
	end
end

function WorldWeapon:Shoot(options)
	task.spawn(function()
		self.Viewmodel:StopAnimation("ReloadEmpty")
		self.Viewmodel:StopAnimation("Reload")
		self.Viewmodel:StopAnimation("Inspect")
		self.Viewmodel:StopAnimation("LoadLoop")
		self._IsWorldWeapon = true
		self.LoadingLoop = false

		if not self.Config.CustomShootAnimation then
			if self.Viewmodel.Animations.Shoot then
				self.Viewmodel:PlayAnimation("Shoot", 0, 1, 1)
			end
			if self.Viewmodel.Animations.Pump then
				local length = self.Viewmodel.Animations.Pump.Length
				local ratio = length / (self.Config.BoltAnimationTime or self.Config.DelayPerShot)
				self.Viewmodel:PlayAnimation("Pump", 0, 1, ratio)
			end
		elseif not self.LowPolyMode then
			self.Config.CustomShootAnimation(self)
		end

		for _, option in options or {} do
			BulletUtil:BulletTrail(
				self.Viewmodel.BarrelAttachment,
				option,
				self.Config.BulletTrailSettings,
				self.Config.BulletTrailColor
			)
		end

		if self.Config.OnShot then
			self.Config.OnShot(self, options[1])
		end

		self.RecoilOffset = CFrame.new(0, 0, -(self.Config.VerticalRecoil or 3) * 0.23)

		if self.Config.ShootSingle then
			local shootSingle = self.Config.ShootSingle
			if self.Config.HasSuppressor and self.Config.SuppressorShootSingle then
				shootSingle = self.Config.SuppressorShootSingle
			end
			SoundUtil:PlaySound(shootSingle, self.Viewmodel.BarrelAttachment.WorldPosition, true)
		end
		if self.Config.LayeredSFXs then
			for duration, layeredSFX in self.Config.LayeredSFXs do
				if tonumber(duration) > 0 then
					for _, v in layeredSFX do
						task.delay(duration, function()
							SoundUtil:PlaySound(v, self.Viewmodel.BarrelAttachment.WorldPosition, true)
						end)
					end
				else
					for _, v in layeredSFX do
						SoundUtil:PlaySound(v, self.Viewmodel.BarrelAttachment.WorldPosition, true)
					end
				end
			end
		end

		if
			isInView(self.Viewmodel.BarrelAttachment.WorldPosition, 50)
			and self.Viewmodel.MuzzleModule
			and peek(Settings.Graphics.ParticleQuality) > 1
		then
			self.Viewmodel.MuzzleModule:Emit(self.Viewmodel)
		end
	end)
end

function WorldWeapon:Destroy()
	stopSlashTrails(self) -- inferred equivalent call
	self.Viewmodel:Destroy()
	self.IsDestroyed = true
end

function deepCopy(weaponConfig)
	local result = {}
	for k, item in pairs(weaponConfig) do
		if type(item) == "table" then
			item = deepCopy(item)
		end
		result[k] = item
	end
	return result
end

return WorldWeapon