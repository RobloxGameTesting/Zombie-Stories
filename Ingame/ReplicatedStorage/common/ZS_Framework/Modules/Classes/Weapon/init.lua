local ReplicatedStorage = game:GetService("ReplicatedStorage")

local common = ReplicatedStorage.common
local sharedResources = ReplicatedStorage.common.SharedResources
local Shared = script.Parent.Parent:WaitForChild("Shared")
local Utils = script.Parent.Parent.Utils
local WeaponUtils = script:WaitForChild("WeaponUtils")
local redEvents = ReplicatedStorage.common.RedEvents

local ItemData = require(common:WaitForChild("ItemData"))
local Viewmodel = require(script.Parent:WaitForChild("Viewmodel"))
local WepConfig = require(common:WaitForChild("WepConfig"))
local RaycastUtil = require(Utils:WaitForChild("RaycastUtil"))
local BulletUtil = require(Utils:WaitForChild("BulletUtil"))
local SharedSprings = require(Shared:WaitForChild("SharedSprings"))
local CameraController = require(script.Parent.Parent.Controllers:WaitForChild("CameraController"))
local MeleeUtil = require(WeaponUtils:WaitForChild("MeleeUtil"))
local ClassMirror = require(
	game.ReplicatedStorage.common:WaitForChild("NPCs_Shared"):WaitForChild("Utils"):WaitForChild("ClassMirror")
)
local Encoder_Util = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/Encoder_Util")
local DamageHelper_Util = require(ReplicatedStorage.common.NPCs_Shared.Utils.DamageHelper_Util)
local Settings = require(common.Settings)
local Signal = require("@game/ReplicatedStorage/common/Signal")
local LocalPlayerController = require("../Controllers/LocalPlayerController")
local AttachmentsRoot = require(sharedResources.Attachments.AttachmentSystem.AttachmentsRoot)
local AmmoDisplay

local CursorRecoilUtil = require(Utils:WaitForChild("CursorRecoilUtil"))
local zap = require("@game/ReplicatedStorage/common/zap")
local HitReg = require(ReplicatedStorage.common.HitReg)
local StatusCore = require(ReplicatedStorage.common.StatusCore)
local HitContext = require(ReplicatedStorage.common.StatusCore.HitContext)

local FrameworkEvents = require(redEvents.Framework.FrameworkEvents)
local Reloading = FrameworkEvents.Reloading
local ReloadingFunction = FrameworkEvents.ReloadingFunction
local Shoot = FrameworkEvents.Shoot
local WeaponUse = FrameworkEvents.WeaponUse

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local SkillTreeData
local _success = pcall(function()
	SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
end)

local Weapon = {}
Weapon.__index = Weapon

Weapon.Hit = Signal.new()
Weapon.HitEntity = Signal.new()

function Weapon.new(p: string, p2)
	local itemId = ItemData:GetItemIdFromName(p) or p
	local weaponConfig = WepConfig:GetWeaponConfig(itemId)

	if not weaponConfig then
		warn("[Weapon] Could not get weapon config of " .. p)
		return nil
	end

	local item = ItemData.List[itemId] or {
		Name = weaponConfig.WeaponName or "NO NAME",
		Rarity = weaponConfig.Rarity or "Stock",
	}

	local self = {}
	self.WeaponId = itemId or weaponConfig.WeaponId
	self.Name = item.Name
	self.Rarity = item.Rarity
	self.BaseConfig = weaponConfig
	self.Config = deepCopy(weaponConfig)

	self.RecoilUtil = CameraController:NewRecoil(self)

	self.Mods = AttachmentsRoot.new(self.Config, p2)

	self.Viewmodel = Viewmodel.new(self)
	self.Viewmodel:ApplyOffset("Offset", weaponConfig.Offset)

	self.Primed = true

	if typeof(self.Config.FireMode) == "string" then
		self.Config.FireMode = { self.Config.FireMode }
	end

	if self.Config.IsMelee then
		MeleeUtil.NewMelee(self)
	end

	self.SelFireMode = 1
	self.FireMode = self.Config.FireMode and self.Config.FireMode[self.SelFireMode]

	if self.Config.AutoLoop then
		self.AutoLoop = Instance.new("Sound")
		self.AutoLoop.Looped = true
		self.AutoLoop.SoundId = "rbxassetid://" .. self.Config.AutoLoop.SoundId
		self.AutoLoop.Parent = workspace
		self.AutoLoopEnd = Instance.new("Sound")
		self.AutoLoopEnd.SoundId = "rbxassetid://" .. self.Config.AutoLoopEnd.SoundId
		self.AutoLoopEnd.Parent = workspace
	end

	self.Equipped = Signal.new()
	self.Destroyed = Signal.new()

	return setmetatable(self, Weapon)
end

function Weapon:Equip()
	if self.Config.FireOnPress then
		self.MouseReleased = true
	end
	local v = 1
	if LocalPlayerController.FocusEnabled then
		v = 1.5
	end

	local quickSwapBonus = self.QuickSwapBonus or 1
	self.QuickSwapBonus = nil

	self.IsEquipped = true
	SharedSprings.EquipSpring.Target = 0
	if self.QuickEquip then
		self.QuickEquip = nil
		SharedSprings.EquipSpring.Position = 0.5
	else
		SharedSprings.EquipSpring.Position = 1.5
	end

	SharedSprings.EquipSpring.Speed = 12 * (self.Config.DrawSpeed or 1) * v * quickSwapBonus

	self.SwingCombo = nil
	self.Viewmodel:StopAnimation("HeavySwing")
	self.Viewmodel:StopAnimation("HeavySwing2")
	self.Viewmodel:StopAnimation("Swing1")
	self.Viewmodel:StopAnimation("Swing2")
	self.Viewmodel:StopAnimation("Inspect")

	if self.Viewmodel.Animations.Block then
		self.Viewmodel:StopAnimation("Block")
	end

	self.Viewmodel:SetEnabled(true)

	self.Equipped:Fire()

	if self.Config.CustomEquip then
		task.spawn(function()
			if not self.Viewmodel.Model then
				repeat
					task.wait()
				until self.IsDestroyed or self.Viewmodel.Model
			end
			if not self.IsDestroyed then
				self.Config.CustomEquip(self.Ammo, self.Viewmodel.Model, {
					Ammo = self.Ammo,
					StoredAmmo = self.StoredAmmo,
				})
			end
		end)
	end
	if self.Config.OnEquipped then
		task.spawn(function()
			self.Config.OnEquipped(self)
		end)
	end
end

function Weapon:ForceUnequip()
	self.IsEquipped = false

	if self.Casting then
		self.CastId = (self.CastId or 0) + 1
		self.Casting = nil
	end
	if self.Config.OnUnequipped then
		task.spawn(self.Config.OnUnequipped, self)
	end
	self.Viewmodel:SetEnabled(false)
end

function Weapon:Unequip()
	self.Bursting = nil
	self.CurrentShot = 1
	local v = 1
	if LocalPlayerController.FocusEnabled then
		v = 1.5
	end

	self.QuickEquip = nil
	self.IsEquipped = false
	SharedSprings.EquipSpring.Target = 1.5
	SharedSprings.EquipSpring.Speed = 12 * (self.Config.HolsterSpeed or 1) * v
	self.CancelUnequip = nil

	local endTime = os.clock() + 2
	repeat
		task.wait()
	until
		SharedSprings.EquipSpring.Position >= 1.3
		or self.CancelUnequip
		or self.IsDestroyed
		or SharedSprings.EquipSpring.Target ~= 1.5
		or os.clock() >= endTime

	if self.IsDestroyed then
		return
	end

	if self.Config.IsMelee then
		if self.Blocking then
			self.Blocking = nil
			self.BlockDebounce = self.BlockCooldown or 0.75
		end
		self.SwingCombo = 1
		self.Charging = nil
		self.MeleeStart = nil
		self.Meleeing = nil

		self.CastId = (self.CastId or 0) + 1
		self.Casting = nil
		if self.PreHeavyDamage then
			self.Config.Damage = self.PreHeavyDamage
			self.PreHeavyDamage = nil
		end

		self.SwingStarted = nil
		self.DoingHeavy = false

		for _, slashTrail in self.Viewmodel.SlashTrails or {} do
			slashTrail.Enabled = false
		end
	end

	if self.CancelUnequip then
		self.IsEquipped = true
		SharedSprings.EquipSpring.Target = 0
		SharedSprings.EquipSpring.Speed = 12 * (self.Config.DrawSpeed or 1)
		return true
	end
	if self.Config.OnUnequipped then
		task.spawn(self.Config.OnUnequipped, self)
	end

	self.Viewmodel:SetEnabled(false)
end

function Weapon:UpdateAmmo()
	if not AmmoDisplay then
		AmmoDisplay = require("../Controllers/HUDController/HUDElements/AmmoDisplay")
	end
	AmmoDisplay:UpdateAmmo(true)
end

function Weapon:FireServerUse(player)
	WeaponUse:FireServer(player)
end

function Weapon:Reload()
	if self.Reloading then return end

	local v = 1
	local v2 = 1
	if LocalPlayerController.FocusEnabled then
		v = 2
		v2 = 0.5
	end

	if
		self.ReloadingTime and self.ReloadingTime > 0
		or self.StoredAmmo <= 0
		or self.Ammo >= self.Config.Ammo
		or self.Config.IsMelee
	then
		if self.Reloaded == nil then
			self.Reloaded = self.Ammo > 0
			self.Viewmodel:StopAnimation("ReloadEmpty")
		end
		if (self.Reloaded or self.Config.IsMelee and not self.Meleeing) and not self.Aiming then
			if self.Viewmodel.Animations.Inspect and not self.Viewmodel.Animations.Inspect.IsPlaying then
				self.Viewmodel:PlayAnimation("Inspect", 0, 1, 1)
				self.Viewmodel:StopAnimation("HeavySwing")
				self.Viewmodel:StopAnimation("HeavySwing2")
				self.Viewmodel:StopAnimation("Swing1")
				self.Viewmodel:StopAnimation("Swing2")
			end

			if self.Config.InspectStart then
				self.Config.InspectStart(self.Viewmodel.Model, self)
			end
		end
		return
	end

	if self.Config.ReloadConditional then
		local success, fn = self.Config.ReloadConditional(self)

		if success then
			fn(self)
			return
		end
	end

	self.Viewmodel:StopAnimation("Inspect")
	self.Viewmodel:StopAnimation("Shoot", 1e-6)
	self.Viewmodel:StopAnimation("Pump")

	local ammo = self.Ammo

	local skill_ReloadSpeedMult = game.Players.LocalPlayer:GetAttribute("Skill_ReloadSpeedMult") or 1
	local reloadSpeedMult = 1
	if SkillTreeData and SkillTreeData.ReloadSpeedMult then
		reloadSpeedMult = Fusion.peek(SkillTreeData.ReloadSpeedMult)
	end

	local v3 = skill_ReloadSpeedMult * reloadSpeedMult

	if self.Config.OnWeaponReload then
		self.Config.OnWeaponReload(self)
	end

	self.ServerFinishedReload = false

	if not self.Reloading then
		self.Viewmodel:StopAnimation(self.Config.FirstDrawAnimation or "")
		self.Viewmodel:StopAnimation(self.Config.DrawAnimation or "")
	end

	self.Reloading = true
	self.Reloaded = false
	self.ReloadFocusActive = if LocalPlayerController.FocusEnabled then true else false

	if self.Config.UsesLoadLoop then
		zap.Reloading.Fire({ Slot = self.Slot })

		self.LoopStage = 1
		self.ReloadingTime = self.Config.LoadStartTime * v2 * v3
		local loadStart = self.Viewmodel.Animations.LoadStart
		if self.Viewmodel.Animations.LoadStartEmpty and self.Ammo <= 0 then
			local loadStartEmpty = self.Viewmodel.Animations.LoadStartEmpty
			local length = loadStartEmpty.Length
			local loadStartEmptyAnimationTime = self.Config.LoadStartEmptyAnimationTime
				or self.Config.LoadStartEmptyTime
			local ratio = length / loadStartEmptyAnimationTime
			loadStartEmpty.Priority = Enum.AnimationPriority.Action
			self.Viewmodel:PlayAnimation("LoadStartEmpty", 0, 1, ratio * v / v3)
			self.ReloadingTime = self.Config.LoadStartEmptyTime * v2 * v3

			self.Primed = true
			self.loadingEmpty = true
			local now = os.clock()
			self.emptyLoadTick = now
			task.delay((self.Config.LoadStartEmptyInsertTime or loadStartEmptyAnimationTime) * v2 * v3, function()
				if self.Reloading and self.emptyLoadTick == now then
					self.Ammo += 1
					self.StoredAmmo -= 1
					self:UpdateAmmo()
				end
			end)
		elseif loadStart then
			local length = loadStart.Length
			local ratio = length / (self.Config.LoadStartAnimationTime or self.Config.LoadStartTime)
			loadStart.Priority = Enum.AnimationPriority.Action
			print("Reload Start SPeed:", ratio)
			self.Viewmodel:PlayAnimation("LoadStart", 0, 1, ratio * v / v3)
		end

		self.Viewmodel.Animations.LoadIdle.Priority = Enum.AnimationPriority.Movement
		self.Viewmodel.Animations.LoadIdle.Looped = true
		self.Viewmodel:PlayAnimation("LoadIdle", 0, 1, 1)
	else
		ReloadingFunction:Call({ self.Slot }):After(function(_, newAmmos)
			local newAmmo = newAmmos[1]
			if self.Config.OnReloadComplete then
				self.Config.OnReloadComplete(self, ammo)
			end
			if newAmmo then
				self.newAmmo = newAmmo
				self.ServerFinishedReload = true
			end
		end)

		v3 *= StatusCore.getWeaponMult(LocalPlayerController.States, self.Config, "ReloadTimeMult")
		v3 *= StatusCore.getWeaponMult(
			LocalPlayerController.States,
			self.Config,
			self.Ammo > 0 and "ReloadPartialMult" or "ReloadEmptyMult"
		)

		local reloadTimeScale = self.Config.ReloadTimeScale
		local emptyReloadTimeScale = self.Config.EmptyReloadTimeScale
		local v4 = self.Config.ReloadTime * v3

		local reloadingTime = (self.Config.EmptyReloadTime or self.Config.ReloadTime) * v3
		local reloadTimeUntilMagInserted = self.Config.ReloadTimeUntilMagInserted
		local emptyReloadTimeUntilBoltPulled = self.Config.EmptyReloadTimeUntilBoltPulled

		local v5 = 1 / v3
		local v6 = (reloadTimeScale or 1) * v5
		local v7 = (emptyReloadTimeScale or 1) * v5

		if LocalPlayerController.FocusEnabled then
			v6 *= 2
			v7 *= 2
			v4 /= 2

			reloadingTime /= 2
			if reloadTimeUntilMagInserted ~= nil then
				reloadTimeUntilMagInserted /= 2
			end
			if emptyReloadTimeUntilBoltPulled ~= nil then
				emptyReloadTimeUntilBoltPulled /= 2
			end
		end

		if self.Ammo > 0 then
			self.Viewmodel:PlayAnimation("Reload", 0, 1, v6)
			self.ReloadingTimeStart = v4
			self.ReloadingTime = v4
			self.ReloadCancelTime = self.ReloadingTime - (reloadTimeUntilMagInserted or self.ReloadingTime)
		else
			self.Viewmodel:PlayAnimation("ReloadEmpty", 0, 1, v7)
			self.ReloadingTimeStart = v4
			self.ReloadingTime = reloadingTime or v4
			self.ReloadCancelTime = self.ReloadingTime - (emptyReloadTimeUntilBoltPulled or self.ReloadingTime)
		end
		self.MagInUpdate = false
	end
end

function Weapon:ReloadFinished()
	local ammoDifference = self.Config.Ammo - self.Ammo

	local newAmmo = self.newAmmo

	if newAmmo then
		self.Ammo = self.newAmmo[1]
		self.StoredAmmo = self.newAmmo[2]
	elseif ammoDifference <= self.StoredAmmo then
		self.Ammo += ammoDifference
		self.StoredAmmo -= ammoDifference
	elseif self.StoredAmmo > 0 then
		self.Ammo += self.StoredAmmo
		self.StoredAmmo = 0
	end
end

function Weapon:Shoot()
	self.Viewmodel:StopAnimation(self.Config.FirstDrawAnimation or "")
	self.Viewmodel:StopAnimation(self.Config.DrawAnimation or "")

	if self.Config.IsMelee then
		self.Viewmodel:StopAnimation("Inspect")
		MeleeUtil.Shoot(self)
		return
	end
	local ammo = self.Ammo
	local slot = self.Slot
	task.spawn(function()
		self.Viewmodel:StopAnimation("ReloadEmpty")
		self.Viewmodel:StopAnimation("Reload")
		self.Viewmodel:StopAnimation("Pump")
		self.Viewmodel:StopAnimation("Inspect")

		self.Viewmodel:StopAnimation("LoadStop")

		self.RecoilUtil:Impulse()
		CursorRecoilUtil:OnShoot(self)

		if self.Config.CustomShootAnimation then
			self.Config.CustomShootAnimation(self)
		else
			self.Viewmodel:PlayAnimation("Shoot", 0, 1, 1)
		end

		self.Viewmodel:Shoot()

		if self.Config.CameraShake then
			CameraController.CameraShakerAlt:ShakeOnce(unpack(self.Config.CameraShake))
		else
			CameraController.CameraShakerAlt:ShakeOnce(4, 15, 0, 0.1, Vector3.new(), Vector3.one)
		end

		if self.Config.ShellOn then
			self.NeedShell = true
		end

		if self.Config.OnPrimaryFire then
			local success, result = pcall(self.Config.OnPrimaryFire, self, {
				IsServer = false,
				Source = game.Players.LocalPlayer,
			})
			if not success then
				warn("[Weapon] OnPrimaryFire error: " .. tostring(result))
			end
		end

		local flag, flag2, flag3, flag4, flag5

		local startPos = game.Players.LocalPlayer.Character.HumanoidRootPart.Position + Vector3.new(0, 1.5, 0)
		local toNetwork = {
			slot,
			ammo,
			startPos,
		}

		local items = {}

		local v = {}
		local byObj = {}
		local byObj2 = {}

		local bulletsPerShot = self.Config.BulletsPerShot or 1
		local sum = (self.Config.Penetration or 0)
			+ StatusCore.getWeaponBonus(LocalPlayerController.States, self.Config, "PenetrationAdd")

		for i = 1, bulletsPerShot do
			local v2 = {}
			local copy = deepCopy(items)
			local prevHit = {}
			local _penetration = self.Config.Penetration
			local flag6 = false
			local position
			repeat
				local raycastResult = RaycastUtil.CastRay(self, #copy >= 1 and copy, CursorRecoilUtil.crosshairRecoil)
				position = raycastResult.Position

				if not flag6 then
					flag6 = true
					table.insert(toNetwork, "b" .. i)
					table.insert(toNetwork, position)
				end

				local instance = raycastResult.Instance
				if not instance then
					break
				end

				local distance = (startPos - instance.Position).Magnitude

				local roundedDistance = string.format("%.2f", distance)

				table.insert(toNetwork, "r" .. roundedDistance)

				local state = {
					startPos = startPos,
					roundedDistance = roundedDistance,
					raycastResult = raycastResult,
					weapon = self,
					prevHit = prevHit,
					ignoreList = copy,
					toNetwork = toNetwork,
				}

				local v3

				Weapon.Hit:Fire(raycastResult, self.WeaponId)

				local result = HitReg:ProcessHit(raycastResult, state)
				local obj
				if result then
					v3 = result

					local model = instance:FindFirstAncestorWhichIsA("Model")
					if model then
						table.insert(prevHit, model)
						table.insert(copy, model)
					else
						table.insert(prevHit, instance)
						table.insert(copy, instance)
					end
				else
					local model = instance:FindFirstAncestorWhichIsA("Model")
					if model then
						obj = ClassMirror:GetObjFromModel(model)

						if obj and obj.ClientShot then
							local v4 = if self.Config.OnHitPerPellet then v2 else v
							local versusMult = v4[obj]
							local uid = instance:GetAttribute("uid")

							local throughHeadArmor = versusMult ~= nil
								and byObj2[obj] == i
								and self.Config.OnHitHeadArmorPierce
								and HitContext.IsHeadshot(obj, uid) == true

							if DamageHelper_Util.IsWallHit(obj, uid) then
								versusMult = versusMult or 1
							elseif versusMult == nil or throughHeadArmor then
								local isHeadArmor = HitContext.IsHeadArmor(obj, uid)
								byObj2[obj] = if isHeadArmor then i else nil
								local flag7 = true
								local onHitPerShotLimit = self.Config.OnHitPerShotLimit
								if onHitPerShotLimit then
									local v5 = byObj[obj] or 0
									flag7 = onHitPerShotLimit > v5
									if flag7 then
										byObj[obj] = v5 + 1
									end
								end

								if flag7 then
									versusMult = HitContext.run({
										Weapon = self,
										Config = self.Config,
										Target = obj,
										Model = model,
										Source = game.Players.LocalPlayer,
										IsServer = false,
										IsHeadshot = HitContext.IsHeadshot(obj, uid),
										IsHeadArmor = isHeadArmor,
										PriorHits = #prevHit,
										ThroughHeadArmor = throughHeadArmor,
									})
								else
									versusMult = 1
								end

								v4[obj] = versusMult
							end
							state.versusMult = versusMult

							v3 = obj:ClientShot(state)
						end
					end
				end

				if v3 then
					if v3.BloodNPC and obj then
						local entry = obj.UIDTable[v3.BloodNPC[3]]
						local localCFrame = entry.CFrame:ToObjectSpace(CFrame.new(position, position))
						local p = localCFrame.p
						v3.BloodNPC[4] = Encoder_Util.EncodePositioningData(p)
						BulletUtil:BloodNPC(unpack(v3.BloodNPC))
						flag = true
					end
					if v3.HitFlesh then
						flag = true
					end
					if v3.HitArmor then
						flag2 = true
					end
					if v3.HitHeadshot then
						flag4 = true
					end
					if v3.Killed then
						flag5 = true
					end
					if v3.BrokeArmor then
						flag3 = true
					end
					if v3.HitWall then
						BulletUtil:MakeImpact(self.Config, raycastResult)
					end
				end

				if self.Config.OnShot then
					self.Config.OnShot(self, raycastResult.Position, v3)
				end

				if not v3 then
					BulletUtil:MakeImpact(self.Config, raycastResult, nil, true)
					table.insert(toNetwork, instance)
					break
				elseif v3.WallBlocked then
					break
				end
			until sum < #prevHit

			BulletUtil:BulletTrail(
				self.Viewmodel.BarrelAttachment,
				position,
				self.Config.BulletTrailSettings,
				self.Config.BulletTrailColor
			)
		end

		self.lastZombieHit = nil

		Shoot:FireServer(toNetwork)
		HitReg:ProcessNetworkQueue()

		if flag5 then
			Weapon.HitEntity:Fire("Kill")
		elseif flag4 then
			Weapon.HitEntity:Fire("Headshot")
		elseif flag3 then
			Weapon.HitEntity:Fire("ArmorBreak", { dontDoSound = true })
		elseif flag2 then
			Weapon.HitEntity:Fire("HitArmor", { dontDoSound = true })
		elseif flag then
			Weapon.HitEntity:Fire("Flesh")
		end
	end)
end

function Weapon:Destroy()
	self.Viewmodel:Destroy()
	self.IsDestroyed = true
	self.Destroyed:Fire()

	self.Equipped:DisconnectAll()
	self.Destroyed:DisconnectAll()
end

function deepCopy(items)
	local result = {}
	for k, item in pairs(items) do
		if type(item) == "table" then
			item = deepCopy(item)
		end
		result[k] = item
	end
	return result
end

return Weapon