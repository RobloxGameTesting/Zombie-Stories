local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Settings = require(ReplicatedStorage.common.Settings)
local StatusCore = require(ReplicatedStorage.common.StatusCore)
local peek = require(ReplicatedStorage.Packages.Fusion).peek

local bindableEvent = Instance.new("BindableEvent")
local now = os.clock()
local flag
local flag2 = true
local lastValue = 100
local endTime = os.clock() + 0.75
local now2 = os.clock()

local sum = 0
local v = 1
local v2 = {}

local rootJoint
local elapsed = 0

local healthChanged

local cframe = CFrame.new()
local cframe2 = CFrame.new()
local y = 0

local cframe3 = CFrame.new(0, -0.25, 0)

local flag3 = false
local vector3 = Vector3.zero
local proneCollider
local weld
local childAddedConnection
local fn, fn2, fn3
local fn4, fn5

local fpHeadCollider
local weld2
local childAddedConnection2
local cframe4 = CFrame.new(0, 1.5, 0)
local endTime2 = 0
local overlapParams = OverlapParams.new()
overlapParams.RespectCanCollide = true

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)
local SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
local Fusion = require(ReplicatedStorage.Packages.Fusion)

local cframe5 = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0)
local cframe6 = CFrame.new(0, 0, 0, -1, 0, 0, 0, -0.1097783, 0.993956029, 0, 0.993956029, 0.1097783)
local cframe7 = CFrame.new(0, 0, 1.25) * cframe6
local cframe8 = CFrame.new(0, 0, -1.5) * cframe6
local cframe9 = CFrame.new(0, -0.5, 1.25) * CFrame.Angles(0, math.pi, 0)

local GameState2 = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local cframes = {
	Normal = cframe5,
	NormalFP = cframe8,
	Slide = cframe7,
	Prone = cframe9,
}

local v3 = 5
local v4 = 5
local v5 = 10
local v6 = 0.25

local now3 = os.clock()

local common = game.ReplicatedStorage.common
local LocalPlayerUtils = script:WaitForChild("LocalPlayerUtils")
local PlayerMovementUtil = LocalPlayerUtils:WaitForChild("PlayerMovementUtil")
local PlayerStateUtil = LocalPlayerUtils:WaitForChild("PlayerStateUtil")
local Shared = script.Parent.Parent:WaitForChild("Shared")
local CurrentCamera = workspace.CurrentCamera
local Resources = script:WaitForChild("Resources")
local LocalPlayer = Players.LocalPlayer

local function moveStaminaCost(x: number) -- 8 equivalent calls inferred from this helper
	if LocalPlayer:GetAttribute("InShootingRange") == false then
		return 0
	end
	return x * (LocalPlayer:GetAttribute("RunMod_MoveStaminaMult") or 1)
end
local AlignPosition = Resources:WaitForChild("AlignPosition")

local SharedSprings = require(Shared:WaitForChild("SharedSprings"))
local PhysBallUtil = require(LocalPlayerUtils:WaitForChild("PhysBallUtil"))
local StanceHipHeight = require(LocalPlayerUtils:WaitForChild("StanceHipHeight"))
local CharacterAnimator = require(script.Parent.Parent.Utils:WaitForChild("CharacterAnimator"))
local ViewmodelManager = require(script.Parent:WaitForChild("ViewmodelManager"))

local AddStamina
local RaycastUtil

local function getTurkeyWalkSpeedRemaining() -- 1 equivalent call inferred from this helper
	local turkeyHuntWalkSpeedBoostExpires = LocalPlayer:GetAttribute("TurkeyHuntWalkSpeedBoostExpires")
	if typeof(turkeyHuntWalkSpeedBoostExpires) == "number" then
		local now = if workspace.GetServerTimeNow then workspace:GetServerTimeNow() else os.clock()

		return turkeyHuntWalkSpeedBoostExpires - now
	end

	return 0
end

local lastValue2 = 0
local flag4 = false
local lastTime = 0

local function GetSafeFirstPersonOffset(hrp, _: boolean): CFrame
	local now = os.clock()
	local flag = now - lastTime > 0.1
	lastTime = now

	if flag4 and not flag then
		return CFrame.new(0, 0, 1.25) * cframe6
	end

	local currentCamera = workspace.CurrentCamera
	local v = currentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
	if v.Magnitude > 0.3 then
		v = v.Unit
	else
		local product = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
		if product.Magnitude > 0.01 then
			v = product.Unit
		else
			v = Vector3.new(0, 0, -1)
		end
	end

	local v7 = -v

	local position = hrp.Position + v * 0.5
	local customRayDirection = RaycastUtil.CustomRayDirection(position, v7 * 3, true)

	local v8 = -hrp.CFrame.LookVector
	local customRayDirection2 = RaycastUtil.CustomRayDirection(hrp.Position, v8 * 3, true)

	local minValue = 3
	if customRayDirection.Instance then
		minValue = math.min(minValue, customRayDirection.Distance - 0.5)
	end
	if customRayDirection2.Instance then
		minValue = math.min(minValue, customRayDirection2.Distance)
	end

	local clamped = math.min(1.25, math.max(0, minValue - 1))

	if flag then
		lastValue2 = clamped
		flag4 = false
	else
		lastValue2 += (clamped - lastValue2) * 0.03
	end

	if lastValue2 >= 1.24 then
		lastValue2 = 1.25
		flag4 = true
	end

	return CFrame.new(0, 0, lastValue2) * cframe6
end

local PlayerHandler = require(common.PlayerHandler)
local Signal = require(common.Signal)

local priority = Enum.RenderPriority.Character.Value + 1

local LocalPlayerController = {}
LocalPlayerController.PlayerVelocity = 0
LocalPlayerController.PlayerVelocityDT = 0
LocalPlayerController.character = nil
LocalPlayerController.head = nil
LocalPlayerController.hrp = nil
LocalPlayerController.humanoid = require(LocalPlayerUtils:WaitForChild("HumanoidUtil"))
LocalPlayerController.PlayerMovementUtil = require(PlayerMovementUtil)
LocalPlayerController.States = PlayerHandler:WaitForPlayerState(LocalPlayer)
LocalPlayerController.CharacterChanged = bindableEvent.Event
LocalPlayerController.StaminaChanged = Signal.new()
LocalPlayerController.ThirdPersonChanged = Signal.new()
LocalPlayerController.MovementEnabled = true
LocalPlayerController.MovementLocks = {}
LocalPlayerController.ThirdPersonForces = {}
LocalPlayerController.LastForceTeleportClock = nil
LocalPlayerController.FocusEnabled = false

LocalPlayerController.SprintPressed = false
LocalPlayerController.CrouchPressed = false
LocalPlayerController.PronePressed = false

LocalPlayerController.RequestSlideJump = false
LocalPlayerController.RequestVault = false
LocalPlayerController.RequestThirdPerson = false
LocalPlayerController.ThirdPersonLocks = {}

LocalPlayerController.ThirdPersonSide = if peek(Settings.Camera.ThirdPersonSide) == 2 then -1 else 1

Settings.SettingsChanged:Connect(function(list)
	if list and list[1] == "Camera" and list[2] == "ThirdPersonSide" then
		LocalPlayerController.ThirdPersonSide = if peek(Settings.Camera.ThirdPersonSide) == 2 then -1 else 1
	end
	if list and list[1] == "Graphics" and list[2] == "ProceduralAnimations" and LocalPlayerController.Animator then
		LocalPlayerController.Animator:SetIKEnabled(peek(Settings.Graphics.ProceduralAnimations))
	end
end)

function LocalPlayerController:HPUpdated(hp: number)
	LocalPlayerController.HP = hp
	LocalPlayerController.humanoid:hpUpdated(hp)
end

function LocalPlayerController:SetWalkSpeedOverride(walkSpeedOverride: number?)
	LocalPlayerController.WalkSpeedOverride = walkSpeedOverride
end

function LocalPlayerController:GetWalkSpeed(): number
	return 13
end

function LocalPlayerController:GetCrouchSpeed(): number
	return 5
end

function LocalPlayerController:SetThirdPersonLocked(key: string, locked: boolean)
	LocalPlayerController.ThirdPersonLocks[key] = if locked then true else nil
end

function LocalPlayerController:GetWalkSpeedOverride()
	return LocalPlayerController.WalkSpeedOverride
end

local function correctedDelta(p, value: number?): number -- 1 equivalent call inferred from this helper
	return 1 - math.exp(-(value or 1) * p)
end

function LocalPlayerController:InfiniteStamina()
	v3 = 0
	v4 = 0
	v5 = 0
	v6 = 0
	game:GetService("SoundService"):PlayLocalSound(workspace.Cola)
end

function LocalPlayerController:Init()
	local CameraController = require("./CameraController")
	local ClassMirror = require("@game/ReplicatedStorage/common/NPCs_Shared/Utils/ClassMirror")
	RaycastUtil = require("../Utils/RaycastUtil")

	PlayerHandler.HealthChanged:Connect(function(health: number, p: number, p2)
		LocalPlayerController:HPUpdated(health)
		if p > 0 then
			CameraController.CameraShaker:ShakeOnce(7, 7, 0, 0.5, Vector3.new(), Vector3.one)

			local adrenalineStamina = Fusion.peek(SkillTreeData.AdrenalineStamina) or 0
			if adrenalineStamina > 0 then
				AddStamina(adrenalineStamina)
			end

			local liveDamagePos = ClassMirror:GetLiveDamagePos(p2)
			if LocalPlayerController.CurrentWeapon and liveDamagePos then
				local vector = -(liveDamagePos - LocalPlayerController.hrp.Position).unit
				local dot = vector:Dot(LocalPlayerController.hrp.CFrame.lookVector)
				local vectorDot = vector:Dot(LocalPlayerController.hrp.CFrame.rightVector)

				LocalPlayerController.CurrentWeapon.Viewmodel:ApplyImpulse(
					CFrame.Angles(math.rad(8) * dot, math.rad(-8) * vectorDot, math.rad(-3) * vectorDot)
				)
			end
		end
		if health <= 0 then
			healthChanged = true
			LocalPlayerController.CrouchPressed = false
			LocalPlayerController.RequestSlideJump = false
			LocalPlayerController.humanoid.HasLanded = true
		elseif healthChanged then
			healthChanged = false
			LocalPlayerController.CrouchPressed = false
			LocalPlayerController.RequestSlideJump = false
			LocalPlayerController.humanoid.HasLanded = true

			if
				LocalPlayerController.PhysBall.chasisLoaded
				and not LocalPlayerController.PhysBall.chasis.Parent
				and not LocalPlayerController.PhysBall.loadingChasis
			then
				PlayerRespawned()
			end
		end
	end)

	LocalPlayer.CharacterRemoving:Connect(function()
		now3 = 0
		bindableEvent:Fire(nil)
	end)

	LocalPlayerController.PlayerMovementUtil:Init()
	LocalPlayerController.PhysBall = PhysBallUtil.new(game.Players.LocalPlayer)

	LocalPlayerController.humanoid:SetJumpPower(30)
	LocalPlayerController.humanoid.Landed:Connect(function()
		SharedSprings.YawSpring.Position = SharedSprings.YawSpring.Position + 0.05
	end)
	LocalPlayerController.humanoid.Jumped:Connect(function()
		SharedSprings.YawSpring.Position = SharedSprings.YawSpring.Position - 0.05
	end)

	RunService.Stepped:Connect(function(_, dt)
		if LocalPlayerController.Animator and LocalPlayerController.character then
			LocalPlayerController.Animator:UpdateStepped(dt)
		end
	end)

	RunService:BindToRenderStep("LPC", priority, function(dt)
		GetNewPlayerCharacter()
		if not LocalPlayerController.humanoid.Humanoid or not LocalPlayerController.character then
			return
		end

		StatesHandler()
		SlidingHandler(dt)
		VaultingHandler()

		local alpha = math.clamp(correctedDelta(dt * 10), 0.01, 1) -- inferred equivalent call

		if LocalPlayerController.Animator then
			LocalPlayerController.Animator:SetState(LocalPlayerController.States)
			LocalPlayerController.Animator:SetLocomotionSuspended(not LocalPlayerController:CanMove())
			LocalPlayerController.Animator:SetWeaponEquipped(LocalPlayerController.CurrentWeapon ~= nil)

			if LocalPlayerController.CurrentWeapon then
				local entry = ViewmodelManager:GetEntry(LocalPlayerController.CurrentWeapon)
				if entry then
					LocalPlayerController.Animator:SetArmControl(entry.GrantedArms.Left, entry.GrantedArms.Right)
				end
			end

			LocalPlayerController.Animator:UpdateRenderStepped(dt)
		end

		HandleHumanoid(alpha)

		if LocalPlayerController.States.Sprinting then
			if not LocalPlayerController.States.Jogging then
				local desperateSprintThreshold = Fusion.peek(SkillTreeData.DesperateSprintThreshold) or 0
				local hp = LocalPlayerController.States.HP or 100
				local maxHP = LocalPlayerController.States.MaxHP or 100
				local v = maxHP > 0 and hp / maxHP or 1
				if desperateSprintThreshold <= 0 or desperateSprintThreshold < v then
					DrainStamina(moveStaminaCost(v6) * alpha) -- inferred equivalent call
				end
			end
		else
			local skill_StaminaRegenMult = LocalPlayer:GetAttribute("Skill_StaminaRegenMult") or 1
			local v = 100
				* (
					(LocalPlayer:GetAttribute("Skill_StaminaMaxMult") or 1)
					* (LocalPlayer:GetAttribute("RunMod_StaminaMaxMult") or 1)
				)
			if v > lastValue and os.clock() > endTime and os.clock() > now3 then
				setStamina(lastValue + alpha * 2 * skill_StaminaRegenMult, v / 100)
			end
		end

		local hasKey = next(LocalPlayerController.ThirdPersonLocks) ~= nil
		if hasKey then
			LocalPlayerController.TPPressed = false
		end

		if LocalPlayerController.TPPressed then
			elapsed += dt
			if elapsed >= 0.33 then
				Resources.tp:Play()
				elapsed = 0
				LocalPlayerController.TPPressed = false
				LocalPlayerController.RequestThirdPerson = not LocalPlayerController.RequestThirdPerson
			end
		else
			if LocalPlayerController.ThirdPerson and elapsed > 0 then
				Resources.swapside:Play()
				if LocalPlayerController.ThirdPersonSide > 0 then
					LocalPlayerController.ThirdPersonSide = -1
				else
					LocalPlayerController.ThirdPersonSide = 1
				end
			end
			elapsed = 0
		end

		local hasKey2 = next(LocalPlayerController.ThirdPersonForces) ~= nil
		if
			(LocalPlayerController.RequestThirdPerson or hasKey2)
			and not LocalPlayerController.States.IsDead
			and not hasKey
		then
			if
				LocalPlayerController.CurrentWeapon
				and LocalPlayerController.CurrentWeapon.Config.AimFOVMultiplier
				and LocalPlayerController.CurrentWeapon.Config.AimFOVMultiplier <= 0.5
				and LocalPlayerController.States.Aiming
			then
				updateThirdPerson(false)
			else
				updateThirdPerson(true)
			end
		else
			updateThirdPerson(false)
			if LocalPlayerController.States.IsDead then
				LocalPlayerController.RequestThirdPerson = false
			end
		end

		if rootJoint then
			local text

			if LocalPlayerController.ThirdPerson then
				text = LocalPlayerController.States.Proning and "Prone" or "Normal"
			else
				text = LocalPlayerController.States.Proning and "Prone"
					or LocalPlayerController.States.Sliding and "Slide"
					or "NormalFP"
				if LocalPlayerController.States.IsDowned or LocalPlayerController.States.IsDead then
					text = "Normal"
				end
			end

			local flag = not LocalPlayerController.ThirdPerson
			local v
			if text == "NormalFP" and LocalPlayerController.hrp then
				v = GetSafeFirstPersonOffset(LocalPlayerController.hrp, flag)
			else
				v = cframes[text]
			end

			cframe2 = cframe2:Lerp(v, alpha)

			local hrp = LocalPlayerController.hrp

			if
				(LocalPlayerController.States.Proning or LocalPlayerController.States.IsDowned)
				and hrp
				and hrp.Parent
			then
				local customRay = RaycastUtil.CustomRay(
					hrp.CFrame.Position,
					hrp.CFrame.Position + Vector3.new(0, -5, 0),
					true
				)

				if customRay.Instance then
					local normal = customRay.Normal
					local lookVector = hrp.CFrame.LookVector
					local unit = normal:Cross(lookVector).Unit
					local unit2 = unit:Cross(normal).Unit

					local cframe10 = CFrame.new(
						0, 0, 0, unit.X, normal.X, unit2.X, unit.Y, normal.Y, unit2.Y, unit.Z, normal.Z, unit2.Z
					)
					local localCFrame = hrp.CFrame.Rotation:ToObjectSpace(cframe10)
					local cframe11 = localCFrame * CFrame.Angles(0, -math.pi, 0)
					cframe = cframe:lerp(cframe11, alpha)
					if weld then
						weld.C0 = weld.C0:Lerp(cframe3 * localCFrame, alpha)
					end
				else
					cframe = cframe:lerp(CFrame.new(), alpha)
					if weld then
						weld.C0 = weld.C0:Lerp(cframe3, alpha)
					end
				end
			else
				cframe = cframe:lerp(CFrame.new(), alpha)
			end

			local c0 = cframe * cframe2
			if LocalPlayerController.ThirdPerson then
				rootJoint.C0 = c0
			else
				local v7 = 0
				if LocalPlayerController.States.Proning then
					v7 = 1
				elseif LocalPlayerController.States.Crouching then
					v7 = 0.25
				end
				y += (v7 - y) * alpha
				if math.abs(y) < 0.01 then
					y = 0
				end
				if LocalPlayerController.States.Crouching and not LocalPlayerController.States.Sliding then
					local cframe10 = CFrame.new(0, y, 0) * CFrame.Angles(math.rad(-90), 0, 0)
					local cframe11 = CFrame.new(0, 0, 1)
					local alpha2 = math.clamp((0.5 - y) / 0.25, 0, 1)
					rootJoint.C0 = c0 * cframe10:Lerp(cframe11, alpha2)
				elseif LocalPlayerController.States.Sliding then
					rootJoint.C0 = c0 * CFrame.new(0, 1, 0)
				else
					rootJoint.C0 = c0 * CFrame.new(0, y, 0)
				end
			end

			if hrp then
				hrp.Size = Vector3.new(2, 2, 1)
			end

			if hrp then
				local torso = LocalPlayerController.character
					and LocalPlayerController.character:FindFirstChild("Torso")
				if torso then
					torso.CanCollide = false
				end

				local proning = LocalPlayerController.States.Proning or LocalPlayerController.States.Diving
				local suppressLocalCharacterColliders = hrp:GetAttribute("SuppressLocalCharacterColliders")
				if suppressLocalCharacterColliders then
					fn2()
					vector3 = Vector3.zero
				elseif proning and flag3 and LocalPlayerController.character then
					fn()
					for _, part in LocalPlayerController.character:GetChildren() do
						if
							part:IsA("BasePart")
							and part.Name ~= "ProneCollider"
							and part.Name ~= "FPHeadCollider"
							and part.Name ~= "Vehicle"
						then
							part.CanCollide = false
						end
					end

					if proning and proneCollider and proneCollider.Parent then
						local position = proneCollider.Position
						local v7 = LocalPlayerController.hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
						if v7.Magnitude > 0.01 then
							v7 = v7.Unit
						end

						local sum = Vector3.zero

						local collisionRayDirection = RaycastUtil.CollisionRayDirection(position, v7 * 4)
						if collisionRayDirection.Instance then
							local v8 = 4 - collisionRayDirection.Distance + 0.5
							if v8 > 0 then
								sum -= v7 * v8
							end
						end

						local collisionRayDirection2 = RaycastUtil.CollisionRayDirection(position, -v7 * 4)
						if collisionRayDirection2.Instance then
							local v8 = 4 - collisionRayDirection2.Distance + 0.5
							if v8 > 0 then
								sum += v7 * v8
							end
						end

						vector3 = sum
					else
						vector3 = Vector3.zero
					end
				elseif not proning and flag3 then
					fn3()
				end

				local flag5 = not suppressLocalCharacterColliders
					and not LocalPlayerController.ThirdPerson
					and not proning
				if flag5 and not fpHeadCollider then
					fn4()
				elseif not flag5 and fpHeadCollider then
					fn5()
				end

				if fpHeadCollider and not fpHeadCollider.CanCollide and os.clock() >= endTime2 then
					local assemblyRootPart = hrp.AssemblyRootPart
					overlapParams.CollisionGroup = fpHeadCollider.CollisionGroup
					overlapParams.FilterDescendantsInstances = { LocalPlayerController.character }
					local found = false

					for _, v7 in workspace:GetPartBoundsInBox(
						hrp.CFrame * cframe4,
						fpHeadCollider.Size,
						overlapParams
					) do
						if v7.AssemblyRootPart ~= assemblyRootPart then
							found = true
							break
						end
					end
					if found then
						endTime2 = os.clock() + 0.1
					else
						fpHeadCollider.CanCollide = true
					end
				end
			end
		end

		LocalPlayerController.PlayerVelocityDT += LocalPlayerController.PlayerVelocity * dt
	end)
end

function LocalPlayerController:DrainStamina(value: number, value2: number, value3: number?)
	DrainStamina(value, value3)
	local skill_StaminaCooldownMult = LocalPlayer:GetAttribute("Skill_StaminaCooldownMult") or 1
	now3 = math.max(now3, os.clock() + (value2 or 0) * (value3 or 1) * skill_StaminaCooldownMult)
end

function LocalPlayerController:GetStamina()
	return lastValue
end

function LocalPlayerController:GetStaminaCostMult(value: number?)
	local v = if LocalPlayerController.States.IsFocused and (value or 1) > 0 then 0.5 else 1
	return (LocalPlayer:GetAttribute("Skill_StaminaCostMult") or 1) * v
end

function LocalPlayerController:RestoreStamina()
	setStamina(
		100
			* (
				(LocalPlayer:GetAttribute("Skill_StaminaMaxMult") or 1)
				* (LocalPlayer:GetAttribute("RunMod_StaminaMaxMult") or 1)
			)
	)
	endTime = 0
	now3 = 0
end

function LocalPlayerController:UpdateInventory(p)
	RefreshWalkspeedChanges()
	v2 = p
end

function LocalPlayerController:UpdateCurrentWeapon()
	RefreshWalkspeedChanges()
end

LocalPlayer:GetAttributeChangedSignal("TurkeyHuntWalkSpeedBoostExpires"):Connect(function()
	RefreshWalkspeedChanges()
end)

local function onStaminaMaxChanged()
	local stamina = (LocalPlayer:GetAttribute("Skill_StaminaMaxMult") or 1)
		* (LocalPlayer:GetAttribute("RunMod_StaminaMaxMult") or 1)
	local value = 100 * stamina
	setStamina(value, stamina)
end
LocalPlayer:GetAttributeChangedSignal("Skill_StaminaMaxMult"):Connect(onStaminaMaxChanged)
LocalPlayer:GetAttributeChangedSignal("RunMod_StaminaMaxMult"):Connect(onStaminaMaxChanged)

local maxOverstrainStaminaGranted = LocalPlayer:GetAttribute("OverstrainStaminaGranted") or 0
LocalPlayer:GetAttributeChangedSignal("OverstrainStaminaGranted"):Connect(function()
	local overstrainStaminaGranted = LocalPlayer:GetAttribute("OverstrainStaminaGranted") or 0
	if overstrainStaminaGranted > maxOverstrainStaminaGranted then
		AddStamina(overstrainStaminaGranted - maxOverstrainStaminaGranted)
	end
	maxOverstrainStaminaGranted = overstrainStaminaGranted
end)

function LocalPlayerController:SetMovementEnabled(movementEnabled: boolean)
	LocalPlayerController.MovementEnabled = movementEnabled
end

function LocalPlayerController:SetMovementLocked(key: string, locked: boolean)
	LocalPlayerController.MovementLocks[key] = if locked then true else nil
end

function LocalPlayerController:CanMove()
	return LocalPlayerController.MovementEnabled and next(LocalPlayerController.MovementLocks) == nil
end

function LocalPlayerController:SetThirdPersonForced(key: string, forced: boolean)
	LocalPlayerController.ThirdPersonForces[key] = if forced then true else nil
end

function LocalPlayerController:FocusActivated(focusEnabled: boolean)
	LocalPlayerController.FocusEnabled = focusEnabled
end

function setStamina(value: number, stamina: number?)
	local max = 100
		* (
			stamina
			or (LocalPlayer:GetAttribute("Skill_StaminaMaxMult") or 1)
				* (LocalPlayer:GetAttribute("RunMod_StaminaMaxMult") or 1)
		)
	value = math.clamp(value, 0, max)
	if value ~= lastValue then
		LocalPlayerController.StaminaChanged:Fire(value)
	end
	lastValue = value
end

function DrainStamina(value: number, value2: number?)
	local product = value * LocalPlayerController:GetStaminaCostMult(value)
	setStamina(lastValue - product)
	if lastValue < 0 then
		setStamina(0)
	end
	endTime = math.max(endTime, os.clock() + 0.75 * (value2 or 1))
end

function AddStamina(x: number)
	setStamina(lastValue + x)
end

function Lerp(p, alpha, t)
	return p * (1 - t) + alpha * t
end

function PlayerRespawned()
	if flag2 then
		flag2 = false
	else
		if LocalPlayerController.PhysBall then
			LocalPlayerController.PhysBall:setActive(false)
			LocalPlayerController.PhysBall:Destroy()
		end
		LocalPlayerController.PhysBall = PhysBallUtil.new(game.Players.LocalPlayer)
	end

	LocalPlayerController.CrouchPressed = false
	LocalPlayerController.PronePressed = false
	LocalPlayerController.RequestSlideJump = false

	if childAddedConnection then
		childAddedConnection:Disconnect()
		childAddedConnection = nil
	end
	if weld then
		weld:Destroy()
		weld = nil
	end
	if proneCollider then
		proneCollider:Destroy()
		proneCollider = nil
	end
	flag3 = false

	if childAddedConnection2 then
		childAddedConnection2:Disconnect()
		childAddedConnection2 = nil
	end
	if weld2 then
		weld2:Destroy()
		weld2 = nil
	end
	if fpHeadCollider then
		fpHeadCollider:Destroy()
		fpHeadCollider = nil
	end
end

fn = function()
	if
		not LocalPlayerController.hrp
		or proneCollider
		or LocalPlayerController.hrp:GetAttribute("SuppressLocalCharacterColliders")
	then
		return
	end
	proneCollider = Instance.new("Part")
	proneCollider.Name = "ProneCollider"
	proneCollider.Size = Vector3.new(2, 1, 1)
	proneCollider.Transparency = 1
	proneCollider.CanCollide = true
	proneCollider.CanQuery = false
	proneCollider.CanTouch = false
	proneCollider.Massless = true
	proneCollider.CollisionGroup = "Player"
	proneCollider.Parent = LocalPlayerController.character

	weld = Instance.new("Weld")
	weld.Part0 = LocalPlayerController.hrp
	weld.Part1 = proneCollider
	weld.C0 = cframe3
	weld.Parent = LocalPlayerController.hrp

	local function addVehicleNoCollision(part1) -- 2 equivalent calls inferred from this helper
		if not proneCollider or not proneCollider.Parent then
			return
		end
		if proneCollider:FindFirstChild("VehicleNoCollision") then
			return
		end
		local vehicleNoCollision = Instance.new("NoCollisionConstraint")
		vehicleNoCollision.Name = "VehicleNoCollision"
		vehicleNoCollision.Part0 = proneCollider
		vehicleNoCollision.Part1 = part1
		vehicleNoCollision.Parent = proneCollider
	end

	local vehicle = LocalPlayerController.character:FindFirstChild("Vehicle")
	if vehicle then
		addVehicleNoCollision(vehicle) -- inferred equivalent call
	end

	childAddedConnection = LocalPlayerController.character.ChildAdded:Connect(function(part)
		if part.Name == "Vehicle" and part:IsA("BasePart") then
			addVehicleNoCollision(part) -- inferred equivalent call
		end
	end)
end

fn2 = function()
	if childAddedConnection then
		childAddedConnection:Disconnect()
		childAddedConnection = nil
	end
	if weld then
		weld:Destroy()
		weld = nil
	end
	if proneCollider then
		proneCollider.CanCollide = false
		proneCollider:Destroy()
		proneCollider = nil
	end
end

local function fn6()
	if not LocalPlayerController.character then
		return
	end
	for _, part in LocalPlayerController.character:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "ProneCollider" and part.Name ~= "Vehicle" then
			part.CanCollide = false
		end
	end
	fn()
	flag3 = true
end

fn3 = function()
	if not LocalPlayerController.character then
		return
	end
	fn2()
	if LocalPlayerController.hrp then
		LocalPlayerController.hrp.CanCollide = true
	end
	flag3 = false
	if LocalPlayerController.head then
		LocalPlayerController.head.CanCollide = true
	end
end

fn4 = function()
	if not LocalPlayerController.hrp or fpHeadCollider then
		return
	end
	endTime2 = 0
	fpHeadCollider = Instance.new("Part")
	fpHeadCollider.Name = "FPHeadCollider"
	fpHeadCollider.Size = Vector3.new(2, 1, 1)
	fpHeadCollider.Transparency = 1
	fpHeadCollider.CanCollide = false
	fpHeadCollider.CanQuery = false
	fpHeadCollider.CanTouch = false
	fpHeadCollider.Massless = true
	fpHeadCollider.CollisionGroup = "Player"
	fpHeadCollider.Parent = LocalPlayerController.character

	weld2 = Instance.new("Weld")
	weld2.Part0 = LocalPlayerController.hrp
	weld2.Part1 = fpHeadCollider
	weld2.C0 = cframe4
	weld2.Parent = LocalPlayerController.hrp

	local function addFPHeadVehicleNoCollision(part1) -- 2 equivalent calls inferred from this helper
		if not fpHeadCollider or not fpHeadCollider.Parent then
			return
		end
		if fpHeadCollider:FindFirstChild("FPHeadVehicleNoCollision") then
			return
		end
		local fpHeadVehicleNoCollision = Instance.new("NoCollisionConstraint")
		fpHeadVehicleNoCollision.Name = "FPHeadVehicleNoCollision"
		fpHeadVehicleNoCollision.Part0 = fpHeadCollider
		fpHeadVehicleNoCollision.Part1 = part1
		fpHeadVehicleNoCollision.Parent = fpHeadCollider
	end

	local vehicle = LocalPlayerController.character:FindFirstChild("Vehicle")
	if vehicle then
		addFPHeadVehicleNoCollision(vehicle) -- inferred equivalent call
	end

	childAddedConnection2 = LocalPlayerController.character.ChildAdded:Connect(function(part)
		if part.Name == "Vehicle" and part:IsA("BasePart") then
			addFPHeadVehicleNoCollision(part) -- inferred equivalent call
		end
	end)
end

fn5 = function()
	if childAddedConnection2 then
		childAddedConnection2:Disconnect()
		childAddedConnection2 = nil
	end
	if weld2 then
		weld2:Destroy()
		weld2 = nil
	end
	if fpHeadCollider then
		fpHeadCollider.CanCollide = false
		fpHeadCollider:Destroy()
		fpHeadCollider = nil
	end
end

function GetNewPlayerCharacter()
	if
		not LocalPlayerController.character
		or not LocalPlayerController.character.Parent
		or LocalPlayerController.character ~= game.Players.LocalPlayer.Character
	then
		if LocalPlayerController.character and not LocalPlayerController.character.Parent then
			LocalPlayerController.character:Destroy()
		end

		if LocalPlayerController.Animator then
			LocalPlayerController.Animator:Destroy()
			LocalPlayerController.Animator = nil
		end
		if game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character.Parent then
			LocalPlayerController.character = game.Players.LocalPlayer.Character
			LocalPlayerController.hrp = LocalPlayerController.character:FindFirstChild("HumanoidRootPart")
			LocalPlayerController.head = LocalPlayerController.character:FindFirstChild("Head")

			bindableEvent:Fire(LocalPlayerController.character)
			PlayerRespawned()

			LocalPlayerController.Animator = CharacterAnimator.new(LocalPlayerController.character, true)
			if LocalPlayerController.Animator then
				LocalPlayerController.Animator:SetRaycastParams(RaycastUtil:GetAltRaycastParams())
				LocalPlayerController.Animator:SetIKEnabled(peek(Settings.Graphics.ProceduralAnimations))
			end
		else
			LocalPlayerController.hrp = nil
			LocalPlayerController.head = nil
			LocalPlayerController.character = nil
		end
	end
	if
		(not LocalPlayerController.hrp or LocalPlayerController.hrp.Parent ~= LocalPlayerController.character)
		and LocalPlayerController.character
	then
		LocalPlayerController.hrp = LocalPlayerController.character:FindFirstChild("HumanoidRootPart")
		LocalPlayerController.head = LocalPlayerController.character:FindFirstChild("Head")
	end

	if
		(not rootJoint or LocalPlayerController.hrp and rootJoint.Parent ~= LocalPlayerController.hrp)
		and LocalPlayerController.character
		and LocalPlayerController.hrp
	then
		LocalPlayerController.hrp.CanCollide = true
		rootJoint = LocalPlayerController.hrp:FindFirstChild("RootJoint")
	end

	if LocalPlayerController.hrp and LocalPlayerController.character then
		local vehicle = LocalPlayerController.character:FindFirstChild("Vehicle")
		if vehicle and not LocalPlayerController.hrp:FindFirstChild("HRPVehicleNoCollision") then
			local hrpVehicleNoCollision = Instance.new("NoCollisionConstraint")
			hrpVehicleNoCollision.Name = "HRPVehicleNoCollision"
			hrpVehicleNoCollision.Part0 = LocalPlayerController.hrp
			hrpVehicleNoCollision.Part1 = vehicle
			hrpVehicleNoCollision.Parent = LocalPlayerController.hrp
		end
	end
end

local v7

local function isTazed() -- 4 equivalent calls inferred from this helper
	return StatusCore.has(LocalPlayerController.States, "Tazed")
end

function VaultingHandler()
	if isTazed() then -- inferred equivalent call
		return
	end
	if LocalPlayerController.humanoid.Humanoid.Jump == true and not LocalPlayerController.Vaulted then
		local dot = LocalPlayerController.humanoid.Humanoid.MoveDirection:Dot(CurrentCamera.CFrame.LookVector)
		if dot > 0.1 and LocalPlayerController.hrp and LocalPlayerController.hrp.Parent then
			local flag, flag5, flag6

			local cframe = LocalPlayerController.hrp.CFrame
			local difference = cframe.Position - Vector3.new(0, 2.5, 0)

			local customRayDirection = RaycastUtil.CustomRayDirection(difference, cframe.LookVector * 3, true)
			if customRayDirection.Instance then
				local angle = math.acos(customRayDirection.Normal:Dot(Vector3.yAxis))

				if angle > 1.37 and angle < 1.77 then
					flag = true
				end
			end

			local difference2 = cframe.Position - Vector3.zero

			local customRayDirection2 = RaycastUtil.CustomRayDirection(difference2, cframe.LookVector * 3, true)
			if customRayDirection2.Instance then
				flag5 = true
			end

			local position = cframe.Position + Vector3.new(0, 3, 0)

			local customRayDirection3 = RaycastUtil.CustomRayDirection(position, cframe.LookVector * 4, true)
			if customRayDirection3.Instance then
				flag6 = true
			end

			if
				not LocalPlayerController.States.Crouching
				and not LocalPlayerController.States.Proning
				and flag
				and (not flag5 or not flag6)
				and LocalPlayerController.hrp:FindFirstChild("RootAttachment")
			then
				Resources.slide_in1:Play()
				LocalPlayerController.humanoid.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
				LocalPlayerController.humanoid.Animations.Vault:Play()
				local impulse = cframe.LookVector + Vector3.new(0, 200, 0)
				LocalPlayerController.hrp:ApplyImpulse(impulse)
				LocalPlayerController.Vaulted = true
				LocalPlayerController.States.Vaulting = true
			end
		end
	elseif not LocalPlayerController.humanoid.Humanoid.Jump then
		LocalPlayerController.Vaulted = false
		LocalPlayerController.States.Vaulting = false
	end
end

function SlidingHandler(_: number)
	if not GameState2.Data.Variables.SlidingEnabled then
		if not LocalPlayerController.States.Sliding then
			return
		end

		LocalPlayerController.RequestSlideJump = false
		LocalPlayerController.RequestCancel = true
	end
	local tazed = isTazed() -- inferred equivalent call
	local touchingSurface = LocalPlayerController.humanoid.WaterSensor
		and LocalPlayerController.humanoid.WaterSensor.TouchingSurface

	local assemblyLinearVelocity
	if LocalPlayerController.hrp then
		assemblyLinearVelocity = LocalPlayerController.hrp.AssemblyLinearVelocity
	else
		assemblyLinearVelocity = 0
	end

	if
		not LocalPlayerController.States.Sliding
		and not tazed
		and not touchingSurface
		and not LocalPlayerController.States.Proning
		and LocalPlayerController.States.Crouching
		and LocalPlayerController.States.Sprinting
		and assemblyLinearVelocity.Magnitude > 10
		and lastValue >= moveStaminaCost(v3) -- inferred equivalent call
	then
		DrainStamina(moveStaminaCost(v3)) -- inferred equivalent call
		LocalPlayerController.States.Sliding = true
		flag = false
		LocalPlayerController.RequestSlide = false
		now = os.clock() + 0.2

		Resources["slide_in" .. math.random(1, 2)]:Play()

		LocalPlayerController.humanoid.Animations.Slide:Play()
		SharedSprings.YawSpring.Position = SharedSprings.YawSpring.Position - 0.1

		local difference = assemblyLinearVelocity - Vector3.new(0, assemblyLinearVelocity.Y, 0)
		LocalPlayerController.PhysBall:setActive(true, 2)

		LocalPlayerController.PhysBall.chasis:ApplyImpulse(difference * 1.5 + Vector3.new(0, -5, 0))
		Resources.slide_loop:Play()
	else
		local flag5 = false
		local isGrounded = LocalPlayerController.PhysBall.isGrounded
		if isGrounded then
			now2 = os.clock() + 0.15
		elseif not isGrounded then
			isGrounded = now2 > os.clock()
		end
		if LocalPlayerController.RequestSlideJump and not flag then
			LocalPlayerController.RequestSlideJump = false
			if
				not tazed
				and LocalPlayerController.States.Sliding
				and lastValue >= moveStaminaCost(v5) -- inferred equivalent call
				and isGrounded
			then
				DrainStamina(moveStaminaCost(v5)) -- inferred equivalent call
				LocalPlayerController.CrouchPressed = false

				flag = true
				now = os.clock() + 0.2

				LocalPlayerController.humanoid.Animations.Slide:Stop()
				Resources.crouch_out:Play()

				LocalPlayerController.PhysBall:jump()
			else
				LocalPlayerController.CrouchPressed = false
				flag5 = true
			end
		end
		if LocalPlayerController.RequestCancel then
			LocalPlayerController.RequestCancel = false
			flag5 = true
		end
		if LocalPlayerController.States.Sliding then
			if LocalPlayerController.States.Crouching and isGrounded and os.clock() > now then
				flag = false
				if not LocalPlayerController.humanoid.Animations.Slide.IsPlaying then
					LocalPlayerController.humanoid.Animations.Slide:Play()
				end
			end

			local magnitude = LocalPlayerController.PhysBall.chasis.AssemblyLinearVelocity.Magnitude
			if
				tazed
				or touchingSurface
				or not LocalPlayerController.States.Crouching and os.clock() > now and isGrounded
				or magnitude < 7 and isGrounded and os.clock() > now
				or LocalPlayerController.States.Proning
				or LocalPlayerController.States.Diving
				or flag5 and isGrounded
				or LocalPlayerController.HP and LocalPlayerController.HP <= 0
				or not LocalPlayerController.hrp
			then
				LocalPlayerController.States.Sliding = false
				LocalPlayerController.RequestCancel = false
				if flag and not LocalPlayerController.States.Diving then
					Resources.prone_dive_landing:Play()
				end
				flag = false
			end

			if not LocalPlayerController.States.Sliding and LocalPlayerController.PhysBall.isActive then
				LocalPlayerController.PhysBall:setActive(false)
				LocalPlayerController.humanoid.Animations.Slide:Stop()
				Resources.slide_loop:Stop()
				flag = false
			else
				local playbackSpeed = (magnitude - 7) / 7
				Resources.slide_loop.Volume = isGrounded and math.clamp(playbackSpeed, 0, 1) or 0
				Resources.slide_loop.PlaybackSpeed = math.clamp(playbackSpeed, 0.5, 1)
			end
		end
	end
end

function RefreshWalkspeedChanges()
	sum = 0
	v = 1

	for _, v8 in v2 do
		if v8 and v8.Config then
			if v8 == LocalPlayerController.CurrentWeapon then
				sum += v8.Config.EquippedWalkspeedChange or 0
				v *= v8.Config.EquippedWalkspeedMultiplier or 1
			else
				sum += v8.Config.HolsteredWalkspeedChange or 0
				v *= v8.Config.HolsteredWalkspeedMultiplier or 1
			end
		end
	end

	local effectObjects = LocalPlayerController.States.StatusEffects.EffectObjects

	if effectObjects then
		for _, effectObject in effectObjects do
			if effectObject.SpeedMult then
				v += effectObject.SpeedMult
			end
		end
	end

	local result = rawget(LocalPlayerController.States, "StatusContainer")
	if result then
		for _, v8 in result:GetAll() do
			if v8.SpeedMult then
				v += v8.SpeedMult
			end
		end
	end

	if getTurkeyWalkSpeedRemaining() > 0 then -- inferred equivalent call
		v += 1
	end
end

local overlapParams2 = OverlapParams.new()
overlapParams2.CollisionGroup = "NPCCollision"
overlapParams2.RespectCanCollide = false

local function getSpeedMultiplier(x)
	return 1 / (1 + 0.5 * x * GameState2.Data.Variables.ZombieSlowdown)
end

function HandleHumanoid(alpha: number)
	local humanoid = LocalPlayerController.humanoid.Humanoid
	if humanoid then
		local v8

		if LocalPlayerController.States.IsDowned then
			v8 = 3
		elseif LocalPlayerController.States.Crouching then
			v8 = 5
		elseif LocalPlayerController.States.Proning then
			v8 = 4
		elseif LocalPlayerController.States.Aiming then
			local currentWeapon = LocalPlayerController.CurrentWeapon
			if currentWeapon and currentWeapon.Config then
				v8 = 9 * (currentWeapon.Config.AimWalkSpeedMultiplier or 1)
			else
				v8 = 9
			end
		elseif LocalPlayerController.States.Blocking then
			v8 = 5
		elseif LocalPlayerController.States.Sprinting then
			v8 = if not LocalPlayerController.States.Jogging then 19 else 15
		else
			v8 = 13
		end

		local skill_MoveSpeedMult = LocalPlayer:GetAttribute("Skill_MoveSpeedMult")
		if typeof(skill_MoveSpeedMult) ~= "number" or skill_MoveSpeedMult <= 0 then
			skill_MoveSpeedMult = 1
		end

		skill_MoveSpeedMult *= LocalPlayer:GetAttribute("RunMod_MoveSpeedMult") or 1

		local clamped = math.max(
			1,
			(v8 + sum) * v * skill_MoveSpeedMult * GameState2.Data.Variables.PlayerSpeed
		)

		if isTazed() then -- inferred equivalent call
			if not v7 or v7.Humanoid ~= humanoid then
				v7 = {
					Humanoid = humanoid,
					Height = humanoid.JumpHeight,
					Enabled = humanoid:GetStateEnabled(Enum.HumanoidStateType.Jumping),
				}
				humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
			end
			humanoid.Jump = false
			humanoid.JumpPower = 0
			humanoid.JumpHeight = 0
			humanoid.WalkSpeed = 0
		else
			if v7 then
				if v7.Humanoid == humanoid then
					humanoid.JumpHeight = v7.Height
					humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, v7.Enabled)
					LocalPlayerController.humanoid:SetJumpPower(LocalPlayerController.humanoid.JumpPower)
				end
				v7 = nil
			end
			humanoid.WalkSpeed = LocalPlayerController.WalkSpeedOverride or Lerp(humanoid.WalkSpeed, clamped, alpha / 2)
		end

		local v9 = 0
		if LocalPlayerController.States.Proning then
			v9 = -1.8
		end
		if LocalPlayerController.States.Crouching or LocalPlayerController.States.Sliding then
			v9 = -1.5
		end
		if LocalPlayerController.States.IsDowned then
			v9 = -1.8
		end

		if
			(LocalPlayerController.States.Proning or LocalPlayerController.States.Crouching)
			and not LocalPlayerController.States.Sliding
			and not LocalPlayerController.States.IsDowned
			and LocalPlayerController.hrp
		then
			local position = LocalPlayerController.hrp.Position
			local customRay = RaycastUtil.CustomRay(position, position + Vector3.new(0, -5, 0), true)
			v9 = StanceHipHeight.target(v9, customRay.Instance and customRay.Normal.Y or nil)
		end

		humanoid.HipHeight = Lerp(humanoid.HipHeight, v9, alpha * 0.5)
		if
			humanoid
			and LocalPlayerController.humanoid.HasLanded == true
			and humanoid.SeatPart == nil
			and LocalPlayerController.hrp
			and humanoid.MoveDirection ~= Vector3.new()
			and LocalPlayerController.PlayerMovementUtil.MoveVector.Magnitude > 0.1
			and not LocalPlayerController.States.Sliding
			and not flag
			and not LocalPlayerController.PlayerMovementUtil.Diving
		then
			LocalPlayerController.PlayerVelocity = math.min(
				20,
				math.max(
					LocalPlayerController.PlayerVelocity * 0.92
						+ (LocalPlayerController.hrp.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).magnitude * 0.075,
					-20
				)
			)
		else
			LocalPlayerController.PlayerVelocity = Lerp(LocalPlayerController.PlayerVelocity, 0, alpha)
		end
	end
end

function StatesHandler()
	local aiming = LocalPlayerController.CurrentWeapon and LocalPlayerController.CurrentWeapon.Aiming or false

	local sprintPressed = LocalPlayerController.SprintPressed

	local humanoid = LocalPlayerController.humanoid.Humanoid

	local dot = humanoid.MoveDirection:Dot(CurrentCamera.CFrame.LookVector)

	local dot2
	if LocalPlayerController.hrp then
		dot2 = humanoid.MoveDirection:Dot(LocalPlayerController.hrp.CFrame.lookVector)
	else
		dot2 = 0
	end

	local isDowned = LocalPlayerController.States.IsDowned
		or LocalPlayerController.States.IsDead
		or isTazed() -- inferred equivalent call
		or next(LocalPlayerController.MovementLocks) ~= nil

	local requiresCrouch = LocalPlayerController.RequiresCrouch
		and not isDowned
		and not humanoid.Sit
		and LocalPlayerController.RequiresCrouch(LocalPlayerController.hrp)
	if requiresCrouch then
		LocalPlayerController.RequestSlideJump = false
	end

	local sprinting
	if
		sprintPressed
		and not requiresCrouch
		and LocalPlayerController.PlayerMovementUtil.Direction.Target.Magnitude > 0.1
		and LocalPlayerController.hrp
		and LocalPlayerController.hrp.Parent
		and LocalPlayerController.hrp.AssemblyLinearVelocity.Magnitude > 5
		and not LocalPlayerController.States.Sliding
		and not aiming
		and not LocalPlayerController.PlayerMovementUtil.Diving
		and not LocalPlayerController.States.Proning
		and not LocalPlayerController.States.Crouching
		and not isDowned
		and LocalPlayerController:CanMove()
	then
		sprinting = true
	else
		sprinting = false
	end

	if
		LocalPlayerController.PronePressed
		and not requiresCrouch
		and not LocalPlayerController.States.Proning
		and not LocalPlayerController.States.Diving
		and LocalPlayerController.hrp
		and not isDowned
	then
		LocalPlayerController.CrouchPressed = false
		LocalPlayerController.States.Proning = true
		fn6()

		local flag = true
		if LocalPlayerController.hrp then
			local moveDirection = LocalPlayerController.humanoid.Humanoid.MoveDirection
			if
				moveDirection.Magnitude > 0.1
				and RaycastUtil.CustomRayDirection(LocalPlayerController.hrp.Position, moveDirection.Unit * 3, true).Instance
			then
				flag = false
			end
		end

		if flag and (sprinting or LocalPlayerController.States.Sliding) and lastValue >= moveStaminaCost(v4) then -- inferred equivalent call
			DrainStamina(moveStaminaCost(v4)) -- inferred equivalent call
			Resources.prone_dive_start:Play()
			LocalPlayerController.humanoid:SetJumpPower(30)
			LocalPlayerController.humanoid.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			LocalPlayerController.States.Diving = true
			local assemblyLinearVelocity = LocalPlayerController.hrp.AssemblyLinearVelocity
			assemblyLinearVelocity -= Vector3.new(0, assemblyLinearVelocity.Y, 0)
			if LocalPlayerController.States.Sliding and LocalPlayerController.humanoid.HasLanded then
				assemblyLinearVelocity = LocalPlayerController.PhysBall.chasis.AssemblyLinearVelocity
				assemblyLinearVelocity -= Vector3.new(0, assemblyLinearVelocity.Y, 0)
			end
			LocalPlayerController.humanoid.HasLanded = false
			LocalPlayerController.hrp:ApplyImpulse(assemblyLinearVelocity * 25)
		elseif flag then
			Resources.prone_in:Play()
		end
	end

	if
		LocalPlayerController.States.Diving
		and (
			LocalPlayerController.humanoid.HasLanded
			or not LocalPlayerController.hrp
			or LocalPlayerController.humanoid.Climbing
			or isDowned
		)
	then
		if LocalPlayerController.hrp then
			Resources.prone_dive_landing:Play()
		else
			LocalPlayerController.humanoid.HasLanded = true
		end

		LocalPlayerController.States.Diving = false
		LocalPlayerController.humanoid:SetJumpPower(30)
	end

	if LocalPlayerController.States.Diving then
		LocalPlayerController.PronePressed = true
		LocalPlayerController.CrouchPressed = false
	end

	if sprinting and LocalPlayerController.States.Proning then
		sprinting = false
	end

	if LocalPlayerController.States.Proning and not LocalPlayerController.States.Diving then
		local prone = LocalPlayerController.humanoid.Animations.Prone
		prone:AdjustSpeed(LocalPlayerController.PlayerVelocity * (dot2 > 0.5 and 1 or -1) / humanoid.WalkSpeed)
		if not prone.IsPlaying then
			prone:Play(0.2, 1, 1)
		end

		if
			LocalPlayerController.hrp
			and LocalPlayerController.hrp.AssemblyLinearVelocity.Magnitude > 3
			and not Resources.prone_move.Playing
		then
			Resources.prone_move:Play()
		elseif Resources.prone_move.Playing and LocalPlayerController.hrp.AssemblyLinearVelocity.Magnitude < 3 then
			prone:AdjustSpeed(1e-7)
			Resources.prone_move:Stop()
		end
	elseif Resources.prone_move.Playing then
		Resources.prone_move:Stop()
	elseif LocalPlayerController.humanoid.Animations.Prone.IsPlaying then
		LocalPlayerController.humanoid.Animations.Prone:Stop(0.0001)
	end

	if isDowned then
		LocalPlayerController.CrouchPressed = false
	end

	if
		LocalPlayerController.States.Proning
		and not LocalPlayerController.States.Diving
		and LocalPlayerController.CrouchPressed
		or not LocalPlayerController.PronePressed and LocalPlayerController.States.Proning
		or LocalPlayerController.States.Proning and isDowned
	then
		if LocalPlayerController.States.Proning then
			if StanceLocked() then
				LocalPlayerController.PronePressed = true
				LocalPlayerController.CrouchPressed = false
			else
				LocalPlayerController.PronePressed = false
				LocalPlayerController.States.Proning = false

				if LocalPlayerController.hrp and vector3.Magnitude > 0.1 then
					LocalPlayerController.hrp.CFrame = LocalPlayerController.hrp.CFrame + vector3
				end
			end
		end

		if
			not LocalPlayerController.States.Proning
			and not LocalPlayerController.States.Sliding
			and not LocalPlayerController.CrouchPressed
		then
			Resources.prone_out:Play()
		end
	end

	if
		not requiresCrouch
		and LocalPlayerController.States.Crouching
		and not LocalPlayerController.CrouchPressed
		and not LocalPlayerController.States.Proning
		and StanceLocked(3)
	then
		LocalPlayerController.CrouchPressed = true
	end

	local crouchPressed = LocalPlayerController.CrouchPressed
		or requiresCrouch and not LocalPlayerController.States.Proning
		or false
	if not LocalPlayerController.States.Crouching and crouchPressed then
		Resources.crouch_in:Play()
	elseif LocalPlayerController.States.Crouching and not crouchPressed then
		Resources.crouch_out:Play()
	end

	if LocalPlayerController.States.Crouching and not LocalPlayerController.States.Diving and not isDowned then
		local crouch = LocalPlayerController.humanoid.Animations.Crouch
		crouch:AdjustSpeed(
			LocalPlayerController.PlayerVelocity * (dot2 > 0.5 and 1 or -1) / humanoid.WalkSpeed
		)
		if not crouch.IsPlaying then
			crouch:Play()
		end
	elseif LocalPlayerController.humanoid.Animations.Crouch.IsPlaying then
		LocalPlayerController.humanoid.Animations.Crouch:Stop()
	end

	if LocalPlayerController.States.IsDowned then
		local downed = LocalPlayerController.humanoid.Animations.Downed
		downed:AdjustSpeed(
			-LocalPlayerController.PlayerVelocity * (dot2 > 0.5 and 1 or -1) / humanoid.WalkSpeed
		)
		if not downed.IsPlaying then
			downed:Play()
		end
	elseif LocalPlayerController.humanoid.Animations.Downed.IsPlaying then
		LocalPlayerController.humanoid.Animations.Downed:Stop()
	end
	LocalPlayerController.States.Crouching = crouchPressed

	if LocalPlayerController.States.IsDead then
		if not LocalPlayerController.humanoid.Animations.Death.IsPlaying then
			LocalPlayerController.humanoid.Animations.Death.Priority = Enum.AnimationPriority.Action4
			LocalPlayerController.humanoid.Animations.Death:Play()
		end
	elseif LocalPlayerController.humanoid.Animations.Death.IsPlaying then
		LocalPlayerController.humanoid.Animations.Death:Stop()
	end

	LocalPlayerController.States.Sprinting = sprinting

	local flag = not LocalPlayerController.ThirdPerson and dot < -0.1 and not LocalPlayerController.FocusEnabled
	LocalPlayerController.States.Jogging = sprinting and (lastValue <= 0 and moveStaminaCost(1) > 0 or flag) -- inferred equivalent call
	LocalPlayerController.States.Aiming = aiming

	LocalPlayerController.States.EquippedGun = if LocalPlayerController.CurrentWeapon then true else false
	LocalPlayerController.States.Blocking = LocalPlayerController.CurrentWeapon
		and LocalPlayerController.CurrentWeapon.Blocking
		or false
	LocalPlayerController.States.Charging = LocalPlayerController.CurrentWeapon
		and LocalPlayerController.CurrentWeapon.DoCharging
		or false
end

function updateThirdPerson(thirdPerson: boolean)
	local thirdPerson2 = LocalPlayerController.ThirdPerson
	LocalPlayerController.ThirdPerson = thirdPerson
	if thirdPerson ~= thirdPerson2 then
		LocalPlayerController.ThirdPersonChanged:Fire(thirdPerson)
	end
end

function StanceLocked(p: number)
	if not LocalPlayerController.hrp then
		return
	end
	local cframe = LocalPlayerController.hrp.CFrame
	local position = cframe.Position
	local v = p or (if LocalPlayerController.CrouchPressed then 2 else 4)
	local customRayDirection = RaycastUtil.CustomRayDirection(position, cframe.UpVector * v, true)
	if customRayDirection.Instance then
		return true
	end
	local position2 = cframe.Position + cframe.LookVector * 1
	local customRayDirection2 = RaycastUtil.CustomRayDirection(position2, cframe.UpVector * v, true)
	if customRayDirection2.Instance then
		return true
	end
	local position3 = cframe.Position + cframe.LookVector * -1
	local customRayDirection3 = RaycastUtil.CustomRayDirection(position3, cframe.UpVector * v, true)
	if customRayDirection3.Instance then
		return true
	end
end

local function setupJumpChanged(humanoid) -- 2 equivalent calls inferred from this helper
	humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
		if not LocalPlayerController:CanMove() then
			humanoid.Jump = false
		end
	end)
end

local function setupSeatedStanceReset(humanoid) -- 2 equivalent calls inferred from this helper
	humanoid.Seated:Connect(function(active)
		if active then
			LocalPlayerController.PronePressed = false
			LocalPlayerController.CrouchPressed = false
		end
	end)
end

local localPlayer = game.Players.LocalPlayer
local Character = localPlayer.Character
if Character then
	local humanoid = Character:WaitForChild("Humanoid")
	setupJumpChanged(humanoid) -- inferred equivalent call
	setupSeatedStanceReset(humanoid) -- inferred equivalent call
end
game.Players.LocalPlayer.CharacterAdded:Connect(function(character)
	local humanoid = character:WaitForChild("Humanoid")
	setupJumpChanged(humanoid) -- inferred equivalent call
	setupSeatedStanceReset(humanoid) -- inferred equivalent call
end)

return LocalPlayerController