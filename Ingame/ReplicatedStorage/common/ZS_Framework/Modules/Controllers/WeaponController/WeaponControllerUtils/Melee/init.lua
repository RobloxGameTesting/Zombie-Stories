local ReplicatedStorage = game:GetService("ReplicatedStorage")

local common = ReplicatedStorage.common
local Utils = script.Parent.Parent.Parent.Parent:WaitForChild("Utils")
local redEvents = game.ReplicatedStorage.common.RedEvents

local BulletUtil = require(Utils:WaitForChild("BulletUtil"))
local MeleeCaster = require(script:WaitForChild("MeleeCaster"))
local Signal = require(common:WaitForChild("Signal"))
local CameraController = require(Utils.Parent.Controllers.CameraController)
local SoundUtil = require(Utils:WaitForChild("SoundUtil"))
local SlashTrailUtil = require(Utils:WaitForChild("SlashTrailUtil"))
local MeleeTiming = require(Utils:WaitForChild("MeleeTiming"))
local ClassMirror = require(
	game.ReplicatedStorage.common:WaitForChild("NPCs_Shared"):WaitForChild("Utils"):WaitForChild("ClassMirror")
)
local HitReg = require(ReplicatedStorage.common.HitReg)
local StatusCore = require(ReplicatedStorage.common.StatusCore)
local HitContext = require(ReplicatedStorage.common.StatusCore.HitContext)
local DamageHelper_Util = require(ReplicatedStorage.common.NPCs_Shared.Utils.DamageHelper_Util)
local Players = game:GetService("Players")
local HUDService = require(game.ReplicatedStorage.common:WaitForChild("HUDService"))
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)

local signal = Signal.new()

local MeleeReg = require(redEvents.Framework.FrameworkEvents).MeleeReg

local Melee = {}
Melee.Hit = Signal.new()

local function correctedDelta(p, value: number?): number -- 1 equivalent call inferred from this helper
	return 1 - math.exp(-(60 * (value or 1)) * p)
end

function Melee.Think(self, p, object)
	local clamped = math.min(correctedDelta(p), 1) -- inferred equivalent call
	local config = self.Config
	local meleeStart = self.MeleeStart
	if self.Meleeing and meleeStart then
		local meleeSwingSpeedMult = Fusion.peek(SkillTreeData.MeleeSwingSpeedMult) or 1
		self.MeleeSwingSpeed = meleeSwingSpeedMult

		local previouslyPlayed = self.PreviouslyPlayed or "Swing1"

		local swingWindow, v, meleeRPMRatio = MeleeTiming.GetSwingWindow(
			config,
			self.DoingHeavy,
			previouslyPlayed,
			meleeSwingSpeedMult
		)
		self.MeleeRPMRatio = meleeRPMRatio

		local swing1 = config.SwingData and (config.SwingData[previouslyPlayed] or config.SwingData.Swing1)

		if not self.SwingStarted then
			if os.clock() >= meleeStart + swingWindow then
				SlashTrailUtil.SetEnabled(self.Viewmodel.SlashTrails, true)

				self.SwingStarted = true
				self.TimesHitEnemy = {}
				self.HitModels = {}
				if swing1 then
					local castId = (self.CastId or 0) + 1
					self.CastId = castId
					self.Casting = true
					task.spawn(function()
						MeleeCaster:StartCast(swing1, signal, self)

						if self.CastId == castId then
							self.Casting = nil
						end
					end)
				end

				if self.DoingHeavy then
					self.PreHeavyDamage = self.Config.Damage
					self.Config.Damage *= self.Config.HeavyDamageMultiplier or 2
				end
			end
		elseif self.SwingStarted then
			local flag = not self.Casting or os.clock() >= meleeStart + v + 1
			if os.clock() >= meleeStart + v and flag then
				self.Casting = nil
				SlashTrailUtil.SetEnabled(self.Viewmodel.SlashTrails, false)
				self.Meleeing = nil
				self.SwingStarted = nil
				if self.DoingHeavy and self.PreHeavyDamage then
					self.Config.Damage = self.PreHeavyDamage
				end
				self.PreHeavyDamage = nil
				self.DoingHeavy = false
			end
		end
	end

	if meleeStart and os.clock() >= meleeStart + (config.SwingComboEnd or 0) then
		self.SwingCombo = 0
	end
	if self.Viewmodel.Animations then
		if self.Viewmodel.Animations.Block then
			local parryOnly = config.ParryOnly
			local function stopBlocking() -- 3 equivalent calls inferred from this helper
				if self.Blocking then
					if not self.Parried then
						self.BlockDebounce = os.clock() + (config.BlockCooldown or 0.75)
					end
					self.Parried = false
					if parryOnly then
						self.ParryDebounce = true
					end
				end

				self.Blocking = false
				self.Viewmodel:StopAnimation("Block", if self.Meleeing then 0 else 0.1)
			end

			local flag = StatusCore.getWeaponBonus(object.States, config, "CantBlock") > 0
			if self.Blocking and StatusCore.has(object.States, "Tazed") then
				stopBlocking() -- inferred equivalent call
			elseif self.Blocking or self.SecondaryAttackDown or object.BlockPressed then
				if
					(self.SecondaryAttackDown or object.BlockPressed)
					and not self.Meleeing
					and not self.DoCharging
					and object:GetStamina() >= 0.01
					and not self.Config.CantBloc
					and (self.BlockDebounce and os.clock() > self.BlockDebounce or not self.BlockDebounce)
					and not (parryOnly and self.ParryDebounce or flag)
				then
					if not self.Blocking and object:GetStamina() >= (config.BlockStaminaRequired or 25) then
						object:DrainStamina(config.BlockStaminaUse or 0)

						local parryWindowBonus = Fusion.peek(SkillTreeData.ParryWindowBonus) or 0
						self.ParryTime = os.clock() + (config.ParryWindow or 0) + parryWindowBonus
						self.Blocking = true
						SoundUtil:PlaySound(self.Config.StartBlockSFX)
					elseif not self.Blocking and object:GetStamina() < (config.BlockStaminaRequired or 25) then
						HUDService.Elements.StaminaDisplay:FlashRequired(config.BlockStaminaRequired or 25)
					end
					if self.Blocking then
						local product = config.BlockStaminaDrain * clamped
						object:DrainStamina(product)
						if self.Config.UseBlockAnimation then
							self.Viewmodel:PlayAnimation("Block", 0.1, 1, 1)
						end
						self.Viewmodel:StopAnimation("HeavySwing")
						self.Viewmodel:StopAnimation("HeavySwing2")
						self.Viewmodel:StopAnimation("Swing1")
						self.Viewmodel:StopAnimation("Swing2")

						if parryOnly and self.ParryTime and os.clock() > self.ParryTime then
							stopBlocking() -- inferred equivalent call
						end
					end
				elseif
					not config.ParryOnly
					or config.ParryOnly and (not self.ParryTime or self.ParryTime and os.clock() > self.ParryTime)
				then
					stopBlocking() -- inferred equivalent call
				end
			elseif config.ParryOnly and not (self.Blocking and self.SecondaryAttackDown or object.BlockPressed) then
				self.ParryDebounce = nil
			end
		end
		if
			self.Viewmodel.Animations.Charge
			and (
				self.Viewmodel.Animations.Charge.IsPlaying
				or self.Charging and os.clock() >= self.PrimaryAttackStart + 0.3
				or self.DoCharging and not self.Charging
			)
		then
			local weaponMult = StatusCore.getWeaponMult(object.States, config, "StaminaCostMult")
			if self.Charging and not self.DoCharging then
				if object:GetStamina() >= config.HeavyStaminaRequired * weaponMult then
					if weaponMult > 0 then
						object:DrainStamina(
							config.HeavyStaminaCost * weaponMult,
							config.ChargedStaminaCooldown,
							config.HeavyStaminaCooldownMultiplier
						)
					end
					self.DoCharging = true
					local animations = self.Viewmodel.Animations

					animations.Charge.Priority = Enum.AnimationPriority.Action
					if animations.Charge2 then
						animations.Charge2.Priority = Enum.AnimationPriority.Action
					end
					self.Viewmodel:PlayAnimation("Charge")
					if self.PreviouslyPlayed then
						self.Viewmodel:StopAnimation(self.PreviouslyPlayed)
						if self.PreviouslyPlayed == "Swing1" then
							self.Viewmodel:PlayAnimation("Charge2")
						end
					end
					if animations.ChargeIdle then
						animations.ChargeIdle.Looped = true
						animations.ChargeIdle.Priority = Enum.AnimationPriority.Movement
						self.Viewmodel:PlayAnimation("ChargeIdle")
					end
				elseif not self.DoCharging and config.HeavyStaminaRequired < 100 then
					HUDService.Elements.StaminaDisplay:FlashRequired(config.HeavyStaminaRequired)
				end
			elseif self.DoCharging and not self.Charging then
				self.DoCharging = false
				self.Viewmodel:StopAnimation("ChargeIdle")
				self.Viewmodel:StopAnimation("Charge")
				self.Viewmodel:StopAnimation("Charge2")
			elseif self.DoCharging and self.Charging then
				local v = config.HeavyChargeStaminaDrain * clamped * weaponMult

				if config.OnlyDrainWhileCharging and os.clock() > self.PrimaryAttackStart + config.ChargeTime then
					v = 0
				end

				object:DrainStamina(v, 1)
			end
		end
	end
end

function Melee.ProcessHit(startPos: Vector3, raycastResult: RaycastResult, weapon, part)
	local instance = raycastResult.Instance
	local config = weapon.Config

	local toNetwork = {}
	local state = {
		startPos = startPos,
		raycastResult = raycastResult,
		weapon = weapon,
		prevHit = {},

		ignoreList = {},

		toNetwork = toNetwork,
	}

	local model = instance:FindFirstAncestorWhichIsA("Model")

	if not weapon.HitModels then
		weapon.HitModels = {}
	end
	if not weapon.HitModels[model] then
		weapon.HitModels[model] = true
		Melee.Hit:Fire(raycastResult, weapon.WeaponId)
	end

	local result = HitReg:ProcessHit(raycastResult, state)
	local obj

	if not result and model then
		obj = ClassMirror:GetObjFromModel(model)
	end

	if result or obj and obj.ClientShot then
		if weapon.TimesHitEnemy.HitTable == nil then
			weapon.TimesHitEnemy.HitTable = {}
		end
		if weapon.TimesHitEnemy.VersusTable == nil then
			weapon.TimesHitEnemy.VersusTable = {}
		end

		local hit = weapon.TimesHitEnemy.HitTable[model]

		if not weapon.TimesHitEnemy.EnemiesHit then
			weapon.TimesHitEnemy.EnemiesHit = 0
		end

		local enemiesHit = weapon.TimesHitEnemy.EnemiesHit

		if enemiesHit < config.MaxEnemiesPerSwing and (not hit or hit and hit < config.MaxHitsPerEnemy) then
			if weapon.TimesHitEnemy.HitTable[model] == nil then
				weapon.TimesHitEnemy.EnemiesHit += 1
				weapon.TimesHitEnemy.HitTable[model] = 1
			else
				weapon.TimesHitEnemy.HitTable[model] += 1
			end

			if
				weapon.TimesHitEnemy.VersusTable[model] == nil
				and not DamageHelper_Util.IsWallHit(obj, instance:GetAttribute("uid"))
			then
				weapon.TimesHitEnemy.VersusTable[model] = HitContext.run({
					Weapon = weapon,
					Config = config,
					Target = obj,
					Model = model,
					Source = Players.LocalPlayer,
					IsServer = false,
					IsHeadshot = if obj then HitContext.IsHeadshot(obj, instance:GetAttribute("uid")) else nil,
					IsHeavy = weapon.DoingHeavy == true,
				})
			end

			state.versusMult = weapon.TimesHitEnemy.VersusTable[model] or 1

			local v = result or obj:ClientShot(state)

			local flag, flag2, flag3, flag4, flag5

			if v then
				if part then
					part.BrickColor = BrickColor.new("Bright green")
				end
				if v.BloodNPC and obj then
					BulletUtil:BloodNPC(unpack(v.BloodNPC))
					flag = true
				end
				if v.HitFlesh then
					flag = true
				end
				if v.HitArmor then
					flag2 = true
				end
				if v.HitHeadshot then
					flag4 = true
				end
				if v.Killed then
					flag5 = true
				end
				if v.BrokeArmor then
					flag3 = true
				end
			end

			HitReg:ProcessNetworkQueue()

			if not result then
				MeleeReg:FireServer({ weapon.Slot, toNetwork[1], toNetwork[2], weapon.TimesHitEnemy.MainTargetUID })
			end

			if flag5 then
				weapon.HitEntity:Fire("Kill")
			elseif flag4 then
				weapon.HitEntity:Fire("Headshot")
			elseif flag3 then
				weapon.HitEntity:Fire("ArmorBreak", { dontDoSound = true })
			elseif flag2 then
				weapon.HitEntity:Fire("HitArmor", { dontDoSound = true })
			elseif flag then
				weapon.HitEntity:Fire("Flesh")
			end

			weapon.lastZombieHit = nil
		else
			if not weapon.TimesHitEnemy.IgnoreTable then
				weapon.TimesHitEnemy.IgnoreTable = {}
			end
			table.insert(weapon.TimesHitEnemy.IgnoreTable, model)
			if part then
				if hit and hit < config.MaxHitsPerEnemy then
					part.BrickColor = BrickColor.new("Cloudy grey")
				else
					part.BrickColor = BrickColor.new("Baby blue")
				end
				part.Transparency = 0.75
			end
		end
	end
end

signal:Connect(Melee.ProcessHit)

return Melee