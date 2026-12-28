local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CurrentCamera = workspace.CurrentCamera
local common = ReplicatedStorage.common
local vModels = ReplicatedStorage.common.SharedResources.VModels
local Ignore = workspace.Ignore
local ViewmodelUtils = script.ViewmodelUtils
local Utils = script.Parent.Parent.Utils
local Controllers = script.Parent.Parent.Controllers
local Shared = script.Parent.Parent.Shared
local Resources = script.Resources

local FakeArmUtil = require(ViewmodelUtils.FakeArmUtil)
local ArmModelUtil = require(ViewmodelUtils.ArmModelUtil)
local GunMovementUtil = require(ViewmodelUtils.GunMovementUtil)
local PointRotationUtil = require(ViewmodelUtils.PointRotationUtil)
local RecoilUtil = require(ViewmodelUtils.RecoilUtil)
local HolographicEffect = require(ViewmodelUtils.HolographicEffect)
local GripBlenderEffect = require(ViewmodelUtils.GripBlenderEffect)
local ScopeHideEffect = require(ViewmodelUtils.ScopeHideEffect)
local BobbingUtil = require(Utils.BobbingUtil)
local SpringUtil = require(Utils.SpringUtil)
local LocalPlayerController = require(Controllers.LocalPlayerController)
local SharedSprings = require(Shared.SharedSprings)
local Promise = require(common.Promise)
local Janitor = require(common.Janitor)
local CameraController = require(Controllers.CameraController)
local WepConfig = require(common.WepConfig)
local RaycastUtil = require(Utils.RaycastUtil)
local CursorRecoilUtil = require(Utils.CursorRecoilUtil)
local SlashTrailUtil = require(Utils.SlashTrailUtil)
local IdleTrackWait = require(Utils.IdleTrackWait)
local AttachmentSystem = require(ReplicatedStorage.common.SharedResources.Attachments.AttachmentSystem)
local DamageFalloffUtil = require(ReplicatedStorage.common.NPCs_Shared.Utils.DamageFalloffUtil)
local Settings = require("@game/ReplicatedStorage/common/Settings")
local peek = require(game:GetService("ReplicatedStorage").Packages.Fusion).peek
local Signal = require("@game/ReplicatedStorage/common/Signal")
local ShellSystem = require(ViewmodelUtils.ShellSystem)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
local AnimatedTextures = require(common.AnimatedTextures)

local count = 0

local cframe = CFrame.new()

local springUtil = SpringUtil.new(0)
springUtil.Target = 0
springUtil.Speed = 13
springUtil.Damper = 0.9

local springUtil2 = SpringUtil.new(0)
springUtil2.Target = 0
springUtil2.Speed = 18
springUtil2.Damper = 1

local springUtil3 = SpringUtil.new(0)
springUtil3.Target = 0
springUtil3.Speed = 19
springUtil3.Damper = 0.7

local springUtil4 = SpringUtil.new(0)
springUtil4.Target = 0
springUtil4.Speed = 20
springUtil4.Damper = 0.7

local springUtil5 = SpringUtil.new(0)
springUtil5.Target = 0
springUtil5.Speed = 20
springUtil5.Damper = 1

local springUtil6 = SpringUtil.new(0)
springUtil6.Target = 0
springUtil6.Speed = 20
springUtil6.Damper = 1

local last = Enum.RenderPriority.Last.Value
local newCFrame = CFrame.new
local Angles = CFrame.Angles
local _ = Vector2.new(0.5, 0.5)

local Viewmodel = {}
Viewmodel.__index = Viewmodel

function Viewmodel.new(weapon)
	local self = {}
	setmetatable(self, Viewmodel)

	self.Weapon = weapon
	self.Config = weapon.Config

	self.Offsets = {}
	self.TotalOffset = CFrame.new()
	self.ImpulseCF = CFrame.new()

	count += 1
	self.Name = "VM_" .. weapon.Name .. "_" .. count
	self.Enabled = false

	self.Animations = {}

	self.Janitor = Janitor.new()

	self.ConfigLoaded = Signal.new()

	self.ManagedByManager = false
	self.ManagerState = "Full"
	self.ManagerGrantedArms = { Right = true, Left = true }
	self.ArmOffsets = {
		Right = CFrame.new(),
		Left = CFrame.new(),
	}
	self.ArmOffsetTargets = {
		Right = CFrame.new(),
		Left = CFrame.new(),
	}
	self.ArmOffsetSpeed = 12

	self.ViewmodelBaseOffset = CFrame.new()
	self.ViewmodelBaseOffsetTarget = CFrame.new()

	self.PrevArmControlled = { Right = true, Left = true }

	self.ForceOneHanded = false

	self.ForceLoweredPosition = false

	self.DedicatedArms = nil

	self.RightArmOnly = false

	self.LeftArmOnly = weapon.IsDualWieldLeft or false

	self.IsMirrored = weapon.IsDualWieldLeft or false

	self.IsDualWieldRight = weapon.IsDualWieldRight or false

	self.UseArmModels = weapon.UseArmModels or false

	self.LoadingFrame = SpringUtil.new(0)
	self.LoadingFrame.Target = 0
	self.LoadingFrame.Speed = 19
	self.LoadingFrame.Damper = 0.7

	self.EquipSpring = SpringUtil.new(0)
	self.EquipSpring.Target = 0
	self.EquipSpring.Speed = 12
	self.EquipSpring.Damper = 0.8

	loadViewmodelPromise(self):catch(function(err)
		warn("[Viewmodel] Failed to load viewmodel for weapon " .. weapon.Name .. ": " .. tostring(err))
	end)

	return self
end

function Viewmodel:SetEnabled(enabled)
	if self.Enabled == enabled then
		return
	end
	self.Enabled = enabled
	if enabled then
		self.LoadingFrame.Position = 1
		self.LoadingFrame.Target = 1

		self.EquipSpring.Position = 1
		self.EquipSpring.Target = 0
		self.EquipSpring.Speed = 12 * (self.Weapon.Config.DrawSpeed or 1)
		local swapSpeedMult = Fusion.peek(SkillTreeData.SwapSpeedMult)
		self.EquipSpring.Speed = self.EquipSpring.Speed * swapSpeedMult

		self.RecoilInstance = RecoilUtil.getOrCreate(self.Weapon)

		if not self.LeftArmOnly and not self.IsMirrored then
			RecoilUtil.CurrentWeapon = self.Weapon
			BobbingUtil.CurrentWeapon = self.Weapon
		end
		local adsSpeed = self.Weapon.Config.ADSSpeed or 1
		springUtil2.Speed = 18 * adsSpeed

		if self.Aimpart then
			self.HRPADSAttachment = Instance.new("Attachment")
			self.HRPADSAttachment.Parent = self.PrimaryPart

			if self._idleAimRelCF then
				self.HRPADSAttachment.WorldCFrame = self.PrimaryPart.CFrame * self._idleAimRelCF:Inverse()
			end

			self.VMAnimInfluenceSpring = SpringUtil.new(0)
			self.VMAnimInfluenceSpring.Target = 0
			self.VMAnimInfluenceSpring.Speed = 10
			self.VMAnimInfluenceSpring.Damper = 0.8
		end
		if self.ViewmodelReady then
			self:Loaded()
		end
		local cframe2 = newCFrame()
		ShellSystem.UsingViewmodelStep = true
		RunService:BindToRenderStep(self.Name, last, function(dt)
			PointRotationUtil.SetActiveViewmodel(self.Weapon)

			adsSpeed = self.Weapon.Config.ADSSpeed or 1
			springUtil2.Speed = 18 * adsSpeed

			local config = self.Weapon.Config

			local isDualWieldRight = self.IsDualWieldRight or self.IsMirrored
			local v = self.Aimpart and not config.AimingDisabled
			local v2 = v and not isDualWieldRight
			if v and not self.Weapon.Aiming and self.Weapon.SecondaryAttackDown and self.Weapon.IsEquipped then
				self:StopAnimation("Inspect")
				self.Weapon.Aiming = true

				if config.CustomAiming then
					config.CustomAiming(self.Model, true)
				end
			elseif self.Weapon.Aiming and (not self.Weapon.SecondaryAttackDown or not self.Weapon.IsEquipped) then
				self.Weapon.Aiming = false

				if config.CustomAiming then
					config.CustomAiming(self.Model, false)
				end
			end
			local v3, v4 = GunMovementUtil:Update(dt, self.Weapon.Aiming)

			local v5 = self.RecoilInstance and self.RecoilInstance:Update(dt, springUtil2, springUtil) or CFrame.new()
			self:UpdatePhysics()

			if
				not self.ViewmodelReady
				and self.ViewmodelLoaded
				and self.Model
				and self.Animations
				and self.Animations.Idle
				and (self.FallbackIdleTimedOut or self.Animations.Idle.Length > 0)
			then
				self.ViewmodelReady = true
				self:Loaded()
			else
				self.LoadingFrame.Target = 0
			end
			if self.Model and self.ViewmodelReady then
				local v6 = (LocalPlayerController.ThirdPerson or LocalPlayerController.hrp)
					and SharedSprings.TPSpring.Position > 0.05

				if self.VMAnimInfluenceSpring then
					if self.Weapon.Reloading then
						self.VMAnimInfluenceSpring.Target = config.ReloadADSInfluence or 0.15
					else
						self.VMAnimInfluenceSpring.Target = 0
					end
				end

				local cframe3

				if v2 then
					local v7
					if self.HRPADSAttachment and self.VMAnimInfluenceSpring then
						v7 = self.Aimpart.CFrame:Lerp(
							self.HRPADSAttachment.WorldCFrame,
							self.VMAnimInfluenceSpring.Position
						)
					else
						v7 = self.Aimpart.CFrame
					end

					local v8 = self.Aimpart == self.DefaultAimpart
						and (self.Model:GetAttribute("SkinAimPartOffset") or newCFrame())
						or newCFrame()
					cframe3 = (v7 * (config.AimOffset or newCFrame()) * v8):toObjectSpace(
						self.PrimaryPart.CFrame
					)
				else
					cframe3 = newCFrame()
				end

				if v6 then
					cframe3 = newCFrame()
				end

				if not self.ForceLoweredPosition then
					if
						self.Weapon.Aiming
						and (not config.DisableADSReload or config.DisableADSReload and not self.Weapon.Reloading)
					then
						springUtil2.Target = 1
					else
						springUtil2.Target = 0
					end
				end

				self.Weapon.ADSStrength = springUtil2.Target >= 1 and springUtil2.Position / springUtil2.Target or 0

				local gripOffset = config.GripOffset
				local v7
				if config.LeftArmGrip and gripOffset then
					v7 = gripOffset:Lerp(newCFrame(), self.Weapon.ADSStrength)
				else
					v7 = newCFrame()
				end

				local alpha = math.clamp(dt * 10, 0.01, 1)
				self.ImpulseCF = self.ImpulseCF:Lerp(CFrame.new(), alpha)

				local dynamicFOVOffsetConstant = config.DynamicFOVOffsetConstant
				local aimDynamicFOVOffsetConstant = config.AimDynamicFOVOffsetConstant or dynamicFOVOffsetConstant
				local cframe4 = CFrame.new()
				local cframe5 = CFrame.new()
				if dynamicFOVOffsetConstant then
					local v8 = math.sin(math.rad(peek(Settings.Graphics.BaseFOV) * 0.5)) + -0.573576436351046
					cframe4 = CFrame.new(0, 0, v8 * dynamicFOVOffsetConstant)
					cframe5 = CFrame.new(0, 0, v8 * aimDynamicFOVOffsetConstant)
				end

				local v8 = cframe4:Lerp(cframe5, if v6 then 0 else springUtil2.Position)
					* BobbingUtil.gunBobCF
					* v3
					* cframe
					* v5
					* self.TotalOffset
					* self.ImpulseCF
					* v7

				local cframe6 = CFrame.new()

				if self.StartingTransform and self.CameraBoneMotor6D then
					local cframe7 = self.StartingTransform * self.CameraBoneMotor6D.Transform:inverse()
					if config.UseAltCameraReload then
						cframe7 -= cframe7.Position
						local _, _, rz = cframe7:ToOrientation()
						cframe7 = Angles(0, 0, rz * 0.05)
					end
					local position = (self.LeftArmOnly or self.IsMirrored) and self.EquipSpring.Position
						or SharedSprings.EquipSpring.Position
					cframe6 = cframe7:Lerp(CFrame.new(), position)
				end

				v8 = v8:Lerp(
					cframe3 * BobbingUtil.gunBobCF * v3 * cframe * v5 * cframe6 * self.ImpulseCF,
					if v6 then 0 else springUtil2.Position
				)

				springUtil4.Target = Lerp(springUtil4.Target, 0, math.clamp(dt * 10 * adsSpeed, 0.0001, 1))
				springUtil5.Target = Lerp(springUtil5.Target, 0, math.clamp(dt * 10 * adsSpeed, 0.0001, 1))

				local cframe7 = CurrentCamera.CFrame

				if
					v6
					and LocalPlayerController.hrp
					and LocalPlayerController.hrp.Parent
					and LocalPlayerController.humanoid.Humanoid
					and LocalPlayerController.humanoid.Humanoid.Health > 0
				then
					local parent = LocalPlayerController.hrp.Parent
					local part = parent:FindFirstChild("HEADCOPY")
					if not part or not part:IsA("BasePart") then
						part = parent:FindFirstChild("Head")
					end
					if not part or not part:IsA("BasePart") then
						part = LocalPlayerController.hrp
					end

					local cframe8 = part.CFrame
					local cframe9 = LocalPlayerController.hrp.CFrame
					local position = springUtil2.Position

					if LocalPlayerController.Animator then
						local proning = LocalPlayerController.States.Proning
						local y = CameraController.Y
						local rx = if proning then math.rad(90) else 0
						local alpha2 = math.clamp(-y / (math.pi / 2), 0, 1)
						local alpha3 = math.clamp(y / (math.pi / 2), 0, 1)

						if proning then
							cframe8 *= newCFrame(0, -1, 0.8)
							cframe9 *= newCFrame(0, -1, 0.8)
						end

						local aimTwistAngle = if proning then 0 else LocalPlayerController.Animator:GetAimTwistAngle()

						local cframe10 = cframe8
							* Angles(rx, 0, 0)
							* Angles(0, aimTwistAngle, 0)
							* Angles(y * 0.5, 0, 0)

						local pitchRecoil = RecoilUtil:GetPitchRecoil()

						local product = cframe9
							* newCFrame(0, 1.5, 0)
							* Angles(y + pitchRecoil * 2, 0, 0)
							* newCFrame():Lerp(not proning and newCFrame(0, 0.5, -1.5) or newCFrame(), alpha2)
							* newCFrame():Lerp(not proning and newCFrame(0, 1, 1.5) or newCFrame(), alpha3)

						cframe7 = cframe10:Lerp(product, position)
					else
						cframe7 = cframe8
					end
				end

				if self.ManagerState == "Lowered" or self.ManagerState == "Hidden" or self.ForceLoweredPosition then
					self.PrimaryPart.CFrame = cframe7 * self.ViewmodelBaseOffset * BobbingUtil.gunBobCF * v3
						* self.TotalOffset * self.ImpulseCF
				else
					local v9 = if springUtil2.Target > 0 then 0 else 1
					local alpha2 = self.LoadingFrame.Position * v9
					local alpha3 = springUtil4.Position * v9
					local alpha4 = springUtil5.Position * v9

					self.PrimaryPart.CFrame = cframe7
						* self.ViewmodelBaseOffset
						* newCFrame():Lerp(newCFrame(0, 0, -0.5) * Angles(math.rad(-15), 0, math.rad(15)), alpha3)
						* newCFrame():Lerp(newCFrame(0, 0, -0.5) * Angles(0, 0, math.rad(-15)), alpha4)
						* newCFrame():Lerp(newCFrame(0, 0, 1), alpha2)
						* v8
				end

				if self.IsMirrored then
					local cframe8 = self.PrimaryPart.CFrame

					cframe8 = CFrame.fromMatrix(
						cframe8.Position,
						cframe8.XVector * -1,
						cframe8.YVector,
						cframe8.ZVector
					)
					self.PrimaryPart.CFrame = cframe8
				end

				if not self.ForceLoweredPosition then
					PointRotationUtil.Update(
						dt,
						self.Model,
						self.Weapon.Aiming,
						springUtil2,
						cframe7,
						cframe5,
						self.Weapon
					)
				end

				local crosshairRecoil = CursorRecoilUtil.crosshairRecoil
				if self.Weapon.Aiming and crosshairRecoil.Magnitude > 0.0001 and self.Aimpart then
					local cframe8 = CFrame.new(Vector3.zAxis, crosshairRecoil * Vector3.one)
					local difference = cframe8 - cframe8.Position

					local cframe9 = self.Aimpart.CFrame
					local localCFrame = cframe9:ToObjectSpace(self.PrimaryPart.CFrame)
					cframe9 *= difference
					self.PrimaryPart.CFrame = cframe9:ToWorldSpace(localCFrame)
				end

				if config.Lasers then
					for _, laser in config.Lasers do
						local entry = laser[1]
						local entry2 = laser[2]

						if not laser[3] then
							laser[3] = SpringUtil.new(0)
							laser[3].Target = 0
							laser[3].Speed = 20
							laser[3].Damper = 1
						end

						local _ = laser[3]
						local position = RaycastUtil.CustomRayDirection(
							entry.CFrame.Position,
							-entry.CFrame.RightVector.Unit * 100
						).Position
						entry.End.WorldCFrame = newCFrame(position)

						local lookVector = cframe7.LookVector

						local dot = lookVector:Dot(-entry.CFrame.RightVector)

						local remaining = 1 - math.abs(dot)

						if remaining > 0.0005 then
							remaining = 1
						end

						if v6 then
							springUtil6.Target = 1 - remaining
						else
							springUtil6.Target = 0
						end

						entry2.BillboardGui.Enabled = true

						local v9
						if LocalPlayerController.ThirdPerson then
							v9 = RaycastUtil.GetShotPoint(crosshairRecoil, 500)
						else
							v9 = RaycastUtil.CastBaseRay().Position
						end
						entry2.Position = position:Lerp(v9, springUtil6.Position)
					end
				end

				local lense = config.Lense
				if lense and self.Reticle then
					HolographicEffect.UpdateReticle(lense, self, cframe7)
				end

				local shadow = config.Shadow
				if shadow and self.ShadowRing then
					HolographicEffect.UpdateShadow(shadow, self, cframe7)
				end

				if config.HideScopeModel then
					ScopeHideEffect.Update(self, config.HideScopeModel, springUtil2)
				end

				local dedicatedArms = self.DedicatedArms or FakeArmUtil.Arms
				local v9 = newCFrame()

				local ownsArm = FakeArmUtil:OwnsArm(self.Model, "Left")
				local fakeArmUtilOwnsArm = FakeArmUtil:OwnsArm(self.Model, "Right")

				if dedicatedArms and ownsArm then
					if config.LeftArmGrip then
						v9 = GripBlenderEffect(dedicatedArms, self.Weapon)
					else
						dedicatedArms.LeftWeld.C0 = newCFrame()
					end
				end

				if ownsArm then
					local enabled
					if self.Weapon.Config.ArmIgnores and self.Weapon.Config.ArmIgnores["Left Arm"] then
						enabled = true
					else
						enabled = false
					end

					if LocalPlayerController.States.IsDowned and not Fusion.peek(SkillTreeData.HasLastStand) then
						enabled = true
					end

					if not self.ManagerGrantedArms.Left or self.ForceOneHanded then
						enabled = true
					end
					if dedicatedArms then
						local left = self.PrevArmControlled.Left
						local left2 = not enabled
						if left and not left2 then
							local leftCFrame = dedicatedArms.Left.CFrame
							local part0CFrame = dedicatedArms.LeftShoulder.Part0.CFrame
							local c1 = dedicatedArms.LeftShoulder.C1
							local c0 = part0CFrame:Inverse() * leftCFrame * c1

							dedicatedArms.LeftShoulder.C0 = c0
							dedicatedArms.LeftShoulder.Enabled = true
							dedicatedArms.LeftWeld.Enabled = false
							TweenService:Create(
								dedicatedArms.LeftShoulder,
								TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
								{ C0 = dedicatedArms.LeftShoulderC0 }
							):Play()
						elseif not left and left2 then
							local leftCFrame = dedicatedArms.Left.CFrame
							local part0CFrame = dedicatedArms.LeftWeld.Part0.CFrame
							local c0 = part0CFrame:Inverse() * leftCFrame

							dedicatedArms.LeftWeld.C0 = c0
							dedicatedArms.LeftWeld.Enabled = true
							dedicatedArms.LeftShoulder.Enabled = false
						else
							dedicatedArms.LeftWeld.Enabled = not enabled
							dedicatedArms.LeftShoulder.Enabled = enabled
						end
						self.PrevArmControlled.Left = left2
					end
				end

				if fakeArmUtilOwnsArm then
					local enabled
					if self.Weapon.Config.ArmIgnores and self.Weapon.Config.ArmIgnores["Right Arm"] then
						enabled = true
					else
						enabled = false
					end

					if not self.ManagerGrantedArms.Right then
						enabled = true
					end
					if dedicatedArms then
						local right = self.PrevArmControlled.Right
						local right2 = not enabled
						if right and not right2 then
							local rightCFrame = dedicatedArms.Right.CFrame
							local part0CFrame = dedicatedArms.RightShoulder.Part0.CFrame
							local c1 = dedicatedArms.RightShoulder.C1
							local c0 = part0CFrame:Inverse() * rightCFrame * c1

							dedicatedArms.RightShoulder.C0 = c0
							dedicatedArms.RightShoulder.Enabled = true
							dedicatedArms.RightWeld.Enabled = false
							TweenService:Create(
								dedicatedArms.RightShoulder,
								TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
								{ C0 = dedicatedArms.RightShoulderC0 }
							):Play()
						elseif not right and right2 then
							local rightCFrame = dedicatedArms.Right.CFrame
							local part0CFrame = dedicatedArms.RightWeld.Part0.CFrame
							local c0 = part0CFrame:Inverse() * rightCFrame

							dedicatedArms.RightWeld.C0 = c0
							dedicatedArms.RightWeld.Enabled = true
							dedicatedArms.RightShoulder.Enabled = false
						else
							dedicatedArms.RightWeld.Enabled = not enabled
							dedicatedArms.RightShoulder.Enabled = enabled
						end
						self.PrevArmControlled.Right = right2
					end
				end

				self:UpdateArmOffsets(dt)

				if
					dedicatedArms
					and self.ManagerState ~= "Lowered"
					and self.ManagerState ~= "Hidden"
					and not self.ForceLoweredPosition
				then
					local lerped = Lerp(0.4, 1, SharedSprings.SprintSpring.Position)

					if self.Weapon.Config.IsMelee then
						lerped = 1
					end

					local cframe8 = (self.PrimaryPart.CFrame * v4 * BobbingUtil.gunBobCF):Lerp(
						self.PrimaryPart.CFrame,
						lerped
					)

					if ownsArm then
						local cframe9 = dedicatedArms.LeftWeld.Part0.CFrame * v9
						local localCFrame = cframe8:ToObjectSpace(cframe9)
						local cframe10 = cframe9 * CFrame.new(0.1, -1.4, 0)

						dedicatedArms.LeftWeld.C0 = dedicatedArms.LeftWeld.Part0.CFrame:Inverse()
							* self.PrimaryPart.CFrame
							* localCFrame

						local worldCFrame = dedicatedArms.LeftWeld.Part0.CFrame:toWorldSpace(CFrame.new(dedicatedArms.LeftWeld.C0.Position))
						dedicatedArms.LeftWeld.C0 = dedicatedArms.LeftWeld.C0 * CFrame.Angles(math.rad(-90), 0, 0)
						local cframe11 = CFrame.lookAt(
							worldCFrame.Position,
							cframe10.Position,
							dedicatedArms.Left.CFrame.UpVector
						) * CFrame.Angles(math.rad(90), 0, 0)
						dedicatedArms.LeftWeld.C0 = dedicatedArms.LeftWeld.Part0.CFrame:toObjectSpace(cframe11)

						dedicatedArms.LeftWeld.C0 = dedicatedArms.LeftWeld.C0 * self.ArmOffsets.Left
					end

					if fakeArmUtilOwnsArm then
						local part0CFrame = dedicatedArms.RightWeld.Part0.CFrame

						local localCFrame = cframe8:ToObjectSpace(part0CFrame)
						local cframe9 = part0CFrame * CFrame.new(-0.1, -1.4, 0)

						dedicatedArms.RightWeld.C0 = dedicatedArms.RightWeld.Part0.CFrame:Inverse()
							* self.PrimaryPart.CFrame
							* localCFrame

						local worldCFrame = dedicatedArms.RightWeld.Part0.CFrame:toWorldSpace(CFrame.new(dedicatedArms.RightWeld.C0.Position))
						dedicatedArms.RightWeld.C0 = dedicatedArms.RightWeld.C0 * CFrame.Angles(math.rad(-90), 0, 0)
						local cframe10 = CFrame.lookAt(
							worldCFrame.Position,
							cframe9.Position,
							dedicatedArms.Right.CFrame.UpVector
						) * CFrame.Angles(math.rad(90), 0, 0)
						dedicatedArms.RightWeld.C0 = dedicatedArms.RightWeld.Part0.CFrame:toObjectSpace(cframe10)

						dedicatedArms.RightWeld.C0 = dedicatedArms.RightWeld.C0 * self.ArmOffsets.Right
					end
				end

				ShellSystem:Update(dt)

				local parent = config.ChainAtt and config.ChainAtt.Parent
				if parent and parent:FindFirstChild("AttachmentPart") then
					local cframe8 = config.ChainAtt.CFrame
					cframe8 -= cframe8.Position
					cframe2 = cframe8
					config.ChainAtt.CFrame = newCFrame(parent.AttachmentPart.Position) * cframe2
				end

				if self.AnimatedTextures then
					AnimatedTextures.update(self.AnimatedTextures)
				end

				if config.CustomRS then
					config.CustomRS(self.Model, { Ammo = self.Weapon.Ammo }, dt)
				end

				if config.AnimateTextureThink then
					config.AnimateTextureThink(self.Model, config, springUtil2, dt, self)
				end
			end
		end)

		return
	end

	self.EquipSpring.Target = 1.5
	self.EquipSpring.Speed = 12 * (self.Weapon.Config.HolsterSpeed or 1)
	ShellSystem.UsingViewmodelStep = false
	if self.Model then
		if self.UseArmModels then
			ArmModelUtil:DetachArms(self.Model)
		else
			FakeArmUtil:Hide(self.Model)
		end
		self.Model.Parent = nil
	end
	RunService:UnbindFromRenderStep(self.Name)
	CameraController:SetCameraBone(nil, nil)

	if self.HRPADSAttachment then
		self.HRPADSAttachment:Destroy()
		self.HRPADSAttachment = nil
	end
end

function Viewmodel:ChangedFiremode()
	springUtil4.Target = 0.3
	springUtil5.Target = -0.2
end

function Viewmodel:GetModel()
	return self.Model
end

function Viewmodel:Destroy()
	self.IsDestroyed = true
	if self.Model then
		self.Model:Destroy()
	end
	if self.Enabled then
		RunService:UnbindFromRenderStep(self.Name)
	end
	if self.HRPADSAttachment then
		self.HRPADSAttachment:Destroy()
		self.HRPADSAttachment = nil
	end
	local janitor = self.Janitor
	if janitor then
		janitor:Destroy()
		self.Janitor = nil
	end
end

function Viewmodel:StopAnimation(key: string)
	if self.Animations and self.Animations[key] then
		self.Animations[key]:Stop()
	end
end

function Viewmodel:PlayAnimation(drawAnimation: string, ...)
	local function AnimationsPromise() -- 1 equivalent call inferred from this helper
		return Promise.new(function(resolve, _, _)
			if not self.Animations then
				repeat
					task.wait()
				until self.Animations
			end
			resolve()
		end)
	end

	local v, v2, v3 = unpack({ ... })
	v = v or 0
	v2 = v2 or 1
	v3 = v3 or 1

	local function round(number, value: number?): number?
		return tonumber(string.format("%." .. (value or 0) .. "f", number))
	end

	return AnimationsPromise():andThen(function() -- inferred equivalent call
		if not self.Animations[drawAnimation] then return end

		self.Animations[drawAnimation]:Play(v, v2, v3)
	end)
end

function Viewmodel:Shoot()
	if not self.Weapon.Config.ShellOn then
		ShellSystem:Eject(self)
	end

	if self.RecoilInstance then
		self.RecoilInstance:Impulse()
	end
	if peek(Settings.Graphics.ParticleQuality) > 1 and self.MuzzleModule then
		pcall(function()
			self.MuzzleModule:Emit(self)
		end)
	end

	if self.Weapon.Config.CustomShoot then
		self.Weapon.Config.CustomShoot(self.Weapon.Ammo, self.Model)
	end
end

function Viewmodel:Loaded()
	local flag = not self.RightArmOnly
	local flag2 = not self.LeftArmOnly

	if self.UseArmModels then
		ArmModelUtil:AttachArms(self.Model, flag2, flag, self.IsMirrored)
	else
		FakeArmUtil:ShowForArms(self.Model, flag, flag2)
	end

	if not self.ForceLoweredPosition then
		PointRotationUtil.NewWeapon(self)
	end

	game:GetService("CollectionService"):AddTag(self.Model, "LocalViewmodel")
	self.Model.Parent = Ignore

	if
		not (
			self.NoCameraBone
			or self.CameraBoneMotor6D
			or self.IgnoreCameraBone
			or self.Weapon.Config.DisableCameraBone
		)
	then
		local head, cameraBoneMotor6D = self.Model:FindFirstChild("Head")
		if head then
			cameraBoneMotor6D = self.Model.Head:FindFirstChild("Camera")
		end
		if not cameraBoneMotor6D then
			cameraBoneMotor6D = self.Model.HumanoidRootPart:FindFirstChild("Camera")
		end
		if not cameraBoneMotor6D then
			cameraBoneMotor6D = self.Model:FindFirstChild("TrackMe", true)
			if not cameraBoneMotor6D then
				cameraBoneMotor6D = self.Model:FindFirstChild("Head 🡪 Handle", true)
			end
		end

		if cameraBoneMotor6D then
			self.StartingTransform = cameraBoneMotor6D.Transform
			self.CameraBoneMotor6D = cameraBoneMotor6D
		else
			self.NoCameraBone = true
		end
	end
	CameraController:SetCameraBone(self.StartingTransform, self.CameraBoneMotor6D)
	local firstDrawAnimation = self.Weapon.Config.FirstDrawAnimation
	local drawAnimation = self.Weapon.Config.DrawAnimation
	if firstDrawAnimation and not self.FirstDrew then
		self.FirstDrew = true
		self:PlayAnimation(firstDrawAnimation):andThen(function()
			self.Animations[firstDrawAnimation].TimePosition = self.Weapon.Config.FirstDrawAnimationTime or 0
		end)
	elseif drawAnimation and not self.Weapon.Reloading then
		local drawSpeed = self.Weapon.Config.DrawSpeed or 1
		self:PlayAnimation(drawAnimation, nil, nil, drawSpeed):andThen(function()
			self.Animations[drawAnimation].TimePosition = self.Weapon.Config.DrawAnimationTime or 0
		end)
	end
end

function Viewmodel:_resolveIdleAimCFrame()
	local viewmodel = self.Weapon.Config.Viewmodel
	if not viewmodel then
		return
	end

	task.spawn(function()
		local viewmodelClone = viewmodel:Clone()
		viewmodelClone:PivotTo(newCFrame(0, 10000, 0))
		viewmodelClone.Parent = workspace.Ignore

		local humanoidRootPart = viewmodelClone:FindFirstChild("HumanoidRootPart")
		local aimpart = viewmodelClone:WaitForChild("KeyParts"):FindFirstChild("Aimpart")
		if not humanoidRootPart or not aimpart then
			viewmodelClone:Destroy()
			return
		end

		local animationController = viewmodelClone:FindFirstChildWhichIsA("AnimationController")
		if not animationController then
			animationController = Instance.new("AnimationController")
			animationController.Parent = viewmodelClone
		end
		local animator = animationController:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = animationController
		end

		local animations = viewmodelClone:FindFirstChild("Animations")
		if not animations then
			viewmodelClone:Destroy()
			return
		end

		local idle = animations:FindFirstChild("Idle")
		if not idle then
			local config = self.Weapon.Config
			idle = config.IsMelee and animations:FindFirstChild("Swing1")
				or config.UsesLoadLoop and animations:FindFirstChild("LoadStart")
				or animations:FindFirstChild("Reload")

			if idle then
				idle = idle:Clone()
				idle.Name = "Idle"
			end
		end

		if not idle then
			viewmodelClone:Destroy()
			return
		end

		local track = animator:LoadAnimation(idle)
		track.Looped = true
		track.Priority = Enum.AnimationPriority.Core
		track:Play(0, 1, 1)

		local cframe = newCFrame()
		local keyPartsAimpart = self.Model
			and self.Model:FindFirstChild("KeyParts")
			and self.Model.KeyParts:FindFirstChild("Aimpart")
		if keyPartsAimpart and self.Aimpart and self.Aimpart ~= keyPartsAimpart then
			cframe = keyPartsAimpart.CFrame:ToObjectSpace(self.Aimpart.CFrame)
		end

		local flag = false
		for _ = 1, 60 do
			RunService.RenderStepped:Wait()

			if self.Weapon.IsDestroyed then
				viewmodelClone:Destroy()
				return
			end

			if not flag and track.Length > 0 then
				track:AdjustSpeed(0.0001)
				track.TimePosition = 0
				flag = true
			end

			local cframe2 = aimpart.CFrame * cframe
			local idleAimRelCF = cframe2:ToObjectSpace(humanoidRootPart.CFrame)
			self._idleAimRelCF = idleAimRelCF

			if self.HRPADSAttachment and self.PrimaryPart then
				self.HRPADSAttachment.WorldCFrame = self.PrimaryPart.CFrame * idleAimRelCF:Inverse()
			end
		end

		track:Stop(0)
		track:Destroy()
		viewmodelClone:Destroy()
	end)
end

local cframe2 = CFrame.new(0.5, 1.5, -0.3) * CFrame.Angles(math.rad(30), 0, math.rad(15))
local cframe3 = CFrame.new(-0.5, 1.5, -0.3) * CFrame.Angles(math.rad(30), 0, math.rad(-15))
local cframe4 = CFrame.new(0, 3, -1) * CFrame.Angles(math.rad(60), 0, 0)

local cframe5 = CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(-20), math.rad(25), 0)

function Viewmodel:ApplyManagerState(managerState: string, managerGrantedArms)
	self.ManagerState = managerState
	self.ManagerGrantedArms = managerGrantedArms

	if managerState == "Lowered" then
		self.ViewmodelBaseOffsetTarget = cframe5

		self.ArmOffsetTargets.Right = cframe4
		self.ArmOffsetTargets.Left = cframe4
	elseif managerState == "Hidden" then
		self.ViewmodelBaseOffsetTarget = CFrame.new(0, -10, 0)
		self.ArmOffsetTargets.Right = cframe4
		self.ArmOffsetTargets.Left = cframe4
	else
		if self.ForceLoweredPosition then
			self.ViewmodelBaseOffsetTarget = cframe5
		else
			self.ViewmodelBaseOffsetTarget = CFrame.new()
		end

		if self.ForceOneHanded then
			self.ArmOffsetTargets.Right = CFrame.new()
			self.ArmOffsetTargets.Left = cframe2
		else
			if managerGrantedArms.Right then
				self.ArmOffsetTargets.Right = CFrame.new()
			else
				self.ArmOffsetTargets.Right = cframe3
			end

			if managerGrantedArms.Left then
				self.ArmOffsetTargets.Left = CFrame.new()
			else
				self.ArmOffsetTargets.Left = cframe2
			end
		end
	end
end

function Viewmodel:SetArmOffset(kind: string, armOffsetTarget: CFrame)
	if kind == "Right" or kind == "Left" then
		self.ArmOffsetTargets[kind] = armOffsetTarget
	end
end

function Viewmodel:GetArmOffset(kind: string)
	if kind == "Right" or kind == "Left" then
		return self.ArmOffsets[kind]
	end
	return CFrame.new()
end

function Viewmodel:UpdateArmOffsets(dt: number)
	local alpha = self.ArmOffsetSpeed * dt
	alpha = math.clamp(alpha, 0.01, 1)

	self.ArmOffsets.Right = self.ArmOffsets.Right:Lerp(self.ArmOffsetTargets.Right, alpha)
	self.ArmOffsets.Left = self.ArmOffsets.Left:Lerp(self.ArmOffsetTargets.Left, alpha)
	self.ViewmodelBaseOffset = self.ViewmodelBaseOffset:Lerp(self.ViewmodelBaseOffsetTarget, alpha)
end

function Viewmodel:CreateDedicatedArms()
	if self.DedicatedArms then
		return self.DedicatedArms
	end
	if not self.Model then
		return nil
	end
	self.DedicatedArms = FakeArmUtil:CreateDedicatedArms(self.Model)
	return self.DedicatedArms
end

function Viewmodel:DestroyDedicatedArms()
	if self.DedicatedArms then
		FakeArmUtil:DestroyDedicatedArms(self.Model)
		self.DedicatedArms = nil
	end
end

function Viewmodel:ApplyImpulse(amount)
	self.ImpulseCF *= amount
end

function Viewmodel:ApplyOffset(key, p: CFrame?)
	self.Offsets[key] = p or CFrame.new()
	updateOffset(self)
end

function Viewmodel:RemoveOffset(key)
	self.Offsets[key] = nil
	updateOffset(self)
end

function Viewmodel:ApplyOffsetImpulse(key, p: CFrame?)
	local offset = self.Offsets[key]
	if offset then
		self.Offsets[key] = offset * (p or CFrame.new())
		updateOffset(self)
	else
		_G:warn("Tried to apply impulse to a non-existant offset: " .. key)
	end
end

function Viewmodel:UpdatePhysics()
	local config = self.Weapon.Config

	if config.BlockSpringSpeed and self.Weapon.Blocking then
		SharedSprings.BlockSpring.Speed = config.BlockSpringSpeed
	else
		SharedSprings.BlockSpring.Speed = 25
	end

	SharedSprings.BlockSpring.Target = if self.Weapon.Blocking then 1 else 0

	local isDualWieldRight = self.IsDualWieldRight or self.IsMirrored
	local v = self.ForceOneHanded and not isDualWieldRight
	if LocalPlayerController.States.Crouching and not self.Weapon.Aiming and not isDualWieldRight and not v then
		springUtil.Target = 1
	else
		springUtil.Target = 0
	end

	local v2 = (LocalPlayerController.ThirdPerson or LocalPlayerController.hrp)
		and SharedSprings.TPSpring.Position > 0.05
	local shouldGunRest = v2 and CameraController:ShouldGunRest()

	local flag = not isDualWieldRight
		or config.DualWieldRestMode == "sprint"
		or typeof(config.DualWieldRestMode) == "CFrame"

	local v3 = self.ForceOneHanded and not isDualWieldRight
	local v4 = flag and not v3

	if LocalPlayerController.States.Sliding then
		SharedSprings.SprintSpring.Target = 0
	elseif LocalPlayerController.States.Sprinting and not config.FireWhileSprinting then
		SharedSprings.SprintSpring.Target = if LocalPlayerController.States.Jogging then 0.5 else 1
	elseif shouldGunRest and v4 then
		SharedSprings.SprintSpring.Target = 1
	else
		SharedSprings.SprintSpring.Target = 0
	end

	PointRotationUtil.UpdateRotation(
		"Sliding",
		nil,
		newCFrame():Lerp(
			self.Weapon.Config.CrouchAnimation or newCFrame(-0.6, 0, 0) * Angles(0, 0, math.rad(45)),
			springUtil.Position
		)
	)

	local cframe6 = newCFrame(0, 0, 0) * Angles(math.rad(-45), math.rad(25), math.rad(25))

	local position = (self.LeftArmOnly or self.IsMirrored) and self.EquipSpring.Position
		or SharedSprings.EquipSpring.Position
	local lerped = newCFrame():Lerp(cframe6, position)

	local sprintOffset = self.Config.SprintOffset
	if isDualWieldRight and self.Config.DualWieldSprintOffset then
		sprintOffset = self.Config.DualWieldSprintOffset
	end
	local lerped2 = CFrame.new():Lerp(sprintOffset, SharedSprings.SprintSpring.Position)
	local lerped3 = CFrame.new():Lerp(self.Config.BlockOffset or newCFrame(), SharedSprings.BlockSpring.Position)

	cframe = lerped2 * lerped3 * lerped
end

function createVM(weapon)
	local name = weapon.Name
	local viewmodel = weapon.Config.Viewmodel
	if viewmodel then
		for i = 1, weapon.Config.BarrelCount or 1 do
			local instance = viewmodel:WaitForChild("KeyParts"):FindFirstChild("Barrel" .. (i > 1 and i or ""))
				or viewmodel.KeyParts.Handle
			if not instance:FindFirstChild("BarrelAttachment") then
				local barrelAttachment = Instance.new("Attachment")
				barrelAttachment.Name = "BarrelAttachment"
				barrelAttachment.Parent = instance
				for _, child in instance:GetChildren() do
					if
						child:IsA("ParticleEmitter")
						or child:IsA("Light")
						or child:IsA("Attachment") and child ~= barrelAttachment
					then
						child.Parent = barrelAttachment
					end
				end
			end
		end
		local viewmodelClone = viewmodel:Clone()
		viewmodelClone.Name = name
		local humanoidRootPart = viewmodelClone:FindFirstChild("HumanoidRootPart")
		if not humanoidRootPart then
			warn("[Viewmodel]: Could not find HumanoidRootPart for weapon: " .. name)
			return
		end

		local animationController = viewmodelClone:FindFirstChildWhichIsA("AnimationController")
		if not animationController then
			animationController = Instance.new("AnimationController")
			animationController.Parent = viewmodelClone
		end
		local animator = animationController:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = animationController
		end
		for _, v in viewmodelClone:QueryDescendants("BasePart") do
			v.CastShadow = false
		end
		return viewmodelClone, humanoidRootPart, animator
	end
	warn("[Viewmodel] Could not find viewmodel for weapon: " .. name)
end

function updateOffset(state)
	state.TotalOffset = CFrame.new()
	for _, offset in pairs(state.Offsets) do
		state.TotalOffset *= offset
	end
end

function loadAnimations(state, animator, animations)
	local tracksByName = {}
	for _, animation in pairs(animations:GetChildren()) do
		if animation:IsA("Animation") then
			local config = state.Weapon.Config
			local track = animator:LoadAnimation(animation)
			track.Looped = animation.Name == "Idle"
			state.Janitor:Add(track, "Destroy")
			state.Janitor:Add(
				track.KeyframeReached:Connect(function(keyframeName)
					if config.KeyFrameSounds[keyframeName] then
						local sound = Instance.new("Sound")
						sound.SoundId = "rbxassetid://"
							.. (config.KeyFrameSounds[keyframeName][1] or config.KeyFrameSounds[keyframeName].SoundId)
						sound.Volume = config.KeyFrameSounds[keyframeName][2]
							or config.KeyFrameSounds[keyframeName].Volume
						sound.Parent = script
						game:GetService("SoundService"):PlayLocalSound(sound)
						game.Debris:AddItem(sound, 10)
					end
					if config.ShellOn and keyframeName == config.ShellOn and state.Weapon.NeedShell then
						state.Weapon.NeedShell = false
						ShellSystem:Eject(state)
					end
					if config.OnKeyframeReached then
						config.OnKeyframeReached(keyframeName, state.Weapon)
					end
					if config.CustomKF then
						config.CustomKF(keyframeName, state.Model, state.Weapon.Config)
					end
				end),
				"Disconnect"
			)
			tracksByName[animation.Name] = track
		end
	end
	if tracksByName.Idle then
		tracksByName.Idle:Play(0, 1, 1)
		tracksByName.Idle.Priority = Enum.AnimationPriority.Idle
		tracksByName.Idle.Looped = true
	else
		local idle = state.Weapon.Config.IsMelee and animations.Swing1:Clone()
			or state.Weapon.Config.UsesLoadLoop and animations.LoadStart:Clone()
			or animations.Reload:Clone()

		idle.Name = "Idle"
		local track = animator:LoadAnimation(idle)
		track.Looped = true
		local result = IdleTrackWait.await(track, {
			isCancelled = function()
				return state.IsDestroyed
			end,
			assetId = idle.AnimationId,
			label = state.Weapon.Name,
		})
		if result == "cancelled" then
			track:Destroy()
			return nil
		end
		state.Janitor:Add(track, "Destroy")
		track:Play(0, 1, 1)
		if result == "loaded" then
			track.TimePosition = track.Length
		end
		track:AdjustSpeed(0)
		if result == "timeout" then
			state.FallbackIdleTimedOut = true
			local result2 = IdleTrackWait.bindLateLoad(track, function()
				if not state.IsDestroyed then
					track.TimePosition = track.Length
					track:AdjustSpeed(0)
				end
			end)
			if result2 then
				state.Janitor:Add(result2, "Disconnect")
			end
		end
		tracksByName.Idle = track
	end

	if tracksByName.IdleLayer then
		tracksByName.IdleLayer:Play(0, 1, 1)
	end
	return tracksByName
end

function setupViewmodel(instance)
	local vm, primaryPart, animator = createVM(instance.Weapon)
	instance.Model = vm
	instance.PrimaryPart = primaryPart

	instance.Barrel = vm:WaitForChild("KeyParts"):FindFirstChild("Barrel") or vm.KeyParts:FindFirstChild("Handle")
	instance.BarrelAttachment = instance.Barrel:WaitForChild("BarrelAttachment", 5)
	if instance.IsDestroyed then
		return
	end
	if not instance.BarrelAttachment then
		error("[Viewmodel] Missing BarrelAttachment for weapon: " .. instance.Weapon.Name)
	end

	instance.Aimpart = vm.KeyParts:FindFirstChild("Aimpart")
	instance.DefaultAimpart = instance.Aimpart

	instance.Animator = animator

	vm.Parent = Ignore
	instance.Animations = loadAnimations(instance, animator, vm:WaitForChild("Animations"))

	if instance.IsDestroyed then
		return
	end
	instance.Animations.Idle.Priority = Enum.AnimationPriority.Core

	if instance.Weapon.Mods then
		AttachmentSystem.DressWeapon(
			vm.Name,
			instance.Weapon.Mods,
			instance.Weapon.Config.AttachmentNodeData,
			vm,
			function(_, p, moduleScript)
				if instance.IsDestroyed then
					return
				end
				local parent = vm.Parent
				vm.Parent = Ignore

				local object
				if moduleScript then
					object = require(moduleScript).new(p, instance.Weapon.Config, instance)
					if object.SettingChanges then
						for k, settingChange in object.SettingChanges do
							if k == "Aimpart" then
								instance.Aimpart = settingChange
								local handle = instance.Model.KeyParts.Handle

								local c1 = settingChange.CFrame:toObjectSpace(handle.CFrame)
								instance.Aimpart:BreakJoints()
								local weld = Instance.new("Weld")
								weld.Name = handle.Name .. ":" .. settingChange.Name
								weld.Part0 = handle
								weld.Part1 = settingChange
								weld.C0 = CFrame.new()
								weld.C1 = c1
								weld.Parent = handle
							elseif k == "Lense" then
								local lense = instance.Weapon.Config.Lense
									and instance.Model.KeyParts:FindFirstChild("Lense")
								local surfaceGui = lense and lense:FindFirstChildWhichIsA("SurfaceGui")
								if surfaceGui then
									surfaceGui.Enabled = false
								end

								if instance.Weapon.Config.Shadow and not object.SettingChanges.Shadow then
									local shadow = instance.Model.KeyParts:FindFirstChild("Shadow")
									local shadowSurfaceGui = shadow and shadow:FindFirstChildWhichIsA("SurfaceGui")
									if shadowSurfaceGui then
										instance.Weapon.Config.Shadow = false
										shadowSurfaceGui.Enabled = false
									end
								end

								instance.LenseIsCircular = settingChange:GetAttribute("IsCircular") == true
								instance.Reticle = settingChange:FindFirstChildWhichIsA("ImageLabel", true)
							elseif k == "Shadow" then
								instance.ShadowRing = settingChange:FindFirstChild("Ring", true)

								if instance.Weapon.Config.Shadow then
									instance.Weapon.Config.Shadow = false
									instance.Model.KeyParts:WaitForChild("Shadow")
										:FindFirstChildWhichIsA("SurfaceGui").Enabled = false
								end
							elseif k == "BarrelAttachment" then
								instance.BarrelAttachment = settingChange
							end
							if
								k == "Damage"
								and instance.Weapon.Config.DamageDropoff
								and not object.SettingChanges.DamageDropoff
							then
								instance.Weapon.Config.DamageDropoff = DamageFalloffUtil.RescaleDropoff(
									instance.Weapon.Config.DamageDropoff,
									instance.Weapon.Config.Damage,
									settingChange
								)
							end
							instance.Weapon.Config[k] = settingChange
						end
					end
				end

				vm.Parent = parent

				return object
			end,
			true
		)
			:expect()
		if instance.IsDestroyed then
			return
		end
	end

	local weaponMods = ReplicatedStorage.common:FindFirstChild("WeaponMods")
	if weaponMods then
		require(weaponMods).Track(instance.Weapon)
	end

	if instance.IsDestroyed then
		return
	end
	instance.AnimatedTextures = AnimatedTextures.collect(vm)

	if instance.Weapon.Config.Lense == true then
		instance.Weapon.Config.Lense = instance.Model.KeyParts:WaitForChild("Lense")
		instance.Weapon.Config.Lense:FindFirstChildWhichIsA("SurfaceGui").Enabled = true
		instance.LenseIsCircular = instance.Weapon.Config.Lense:GetAttribute("IsCircular") == true
		instance.Reticle = instance.Weapon.Config.Lense:FindFirstChildWhichIsA("ImageLabel", true)
	end

	if instance.Weapon.Config.Shadow == true then
		instance.Weapon.Config.Shadow = instance.Model.KeyParts:WaitForChild("Shadow")
		instance.Weapon.Config.Shadow:FindFirstChildWhichIsA("SurfaceGui").Enabled = true
		instance.ShadowRing = instance.Weapon.Config.Shadow:FindFirstChildWhichIsA("ImageLabel", true)
	end

	if instance.Weapon.Config.MuzzleModule then
		local moduleScript = ReplicatedStorage.common.SharedResources.MuzzleFlash[instance.Weapon.Config.MuzzleModule]
		moduleScript.Effects.MuzzleModuleFX:Clone().Parent = instance.BarrelAttachment
		instance.MuzzleModule = require(moduleScript)
	end

	instance.EjectionAttachment = instance.Model.KeyParts.Handle:FindFirstChild("BulletEjection")
	if instance.EjectionAttachment and not instance.EjectionAttachment:IsA("Attachment") then
		instance.EjectionAttachment = nil
	end

	vm.Parent = nil

	instance.ViewmodelLoaded = true
	instance.ConfigLoaded:Fire()

	if instance.Weapon.Config.IsMelee then
		SlashTrailUtil.CollectDeferred(instance, vm)
	end

	instance:_resolveIdleAimCFrame()
end

function loadViewmodelPromise(instance)
	return WepConfig:StreamViewmodel(instance.Weapon.WeaponId):andThen(function(viewmodel)
		instance.Weapon.Config.Viewmodel = viewmodel
		if not instance.IsDestroyed and not instance.Weapon.IsDestroyed then
			setupViewmodel(instance)
		end
	end)
end

function Lerp(p, alpha, t)
	return p * (1 - t) + alpha * t
end

return Viewmodel