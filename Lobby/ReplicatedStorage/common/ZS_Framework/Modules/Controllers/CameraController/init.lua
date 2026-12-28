local UserGameSettings = UserSettings():GetService("UserGameSettings")
local ContextActionService = game:GetService("ContextActionService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera

local Resources = script.Resources

local Ignore = workspace:WaitForChild("Ignore")
local remotes = ReplicatedStorage.common:WaitForChild("Remotes")

local CameraUtils = script:WaitForChild("CameraUtils")

local parent = script.Parent
local classes = parent.Parent:WaitForChild("Classes")
local utils = parent.Parent:WaitForChild("Utils")
local Shared = parent.Parent:WaitForChild("Shared")
local redEvents = game.ReplicatedStorage.common.RedEvents

local SpringUtil = require(utils:WaitForChild("SpringUtil"))

local Fusion = require(ReplicatedStorage.Packages.Fusion)

local SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
local SkillTreeMain = require(ReplicatedStorage.common.skillTree.SkillTreeMain)
local unseatCharacter = require(ReplicatedStorage.common.ZS_Shared.Util.unseatCharacter)

local cframe = CFrame.new()

local springUtil = SpringUtil.new(0)
springUtil.Target = 0
springUtil.Speed = 15
springUtil.Damper = 0.9

local springUtil2 = SpringUtil.new(0)
springUtil2.Target = 0
springUtil2.Speed = 12
springUtil2.Damper = 0.9

local springUtil3 = SpringUtil.new(Vector3.new())
springUtil3.Target = Vector3.new(0.01, 0.01, 0.01)
springUtil3.Speed = 12
springUtil3.Damper = 0.9

local rx = 0

local currentPosition

local _ = CFrame.new()

local connections = {}

local recoilUtils = {}
local cframe2 = CFrame.new()

local v
local v2
local cameraBoneAngle = CFrame.new()

local cameraShakeCF = CFrame.new()
local cframe3 = CFrame.new()
local cframe4 = CFrame.new()

local list = {}

local flag = false

local positions = {}
local currentDistance
local sum = 0

local function IsInThumbstickArea(position: Vector3): boolean
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local touchGui = playerGui and playerGui:FindFirstChild("TouchGui")
	local touchControlFrame = touchGui and touchGui:FindFirstChild("TouchControlFrame")
	if not touchControlFrame then
		return false
	end

	local thumbstickFrame = touchControlFrame:FindFirstChild("ThumbstickFrame")
	if thumbstickFrame and thumbstickFrame.Visible then
		local absolutePosition = thumbstickFrame.AbsolutePosition
		local position2 = absolutePosition + thumbstickFrame.AbsoluteSize

		if
			position.X >= absolutePosition.X
			and position.Y >= absolutePosition.Y
			and position.X <= position2.X
			and position.Y <= position2.Y
		then
			return true
		end
	end

	local dynamicThumbstickFrame = touchControlFrame:FindFirstChild("DynamicThumbstickFrame")
	if dynamicThumbstickFrame and dynamicThumbstickFrame.Visible then
		local absolutePosition = dynamicThumbstickFrame.AbsolutePosition
		local position2 = absolutePosition + dynamicThumbstickFrame.AbsoluteSize

		if
			position.X >= absolutePosition.X
			and position.Y >= absolutePosition.Y
			and position.X <= position2.X
			and position.Y <= position2.Y
		then
			return true
		end
	end

	return false
end

local currentMagnificationSensitivity = 1

local cframe5 = CFrame.new()
local _ = CFrame.new()
local _ = CFrame.new()

local headCol, weld
local canCollide = true
local endTime = 0
local overlapParams = OverlapParams.new()
overlapParams.RespectCanCollide = true

local _ = Vector2.new(1, 0.77) * math.rad(4)

local RecoilUtil = require(CameraUtils:WaitForChild("RecoilUtil"))
local TransparencyUtil = require(CameraUtils:WaitForChild("TransparencyUtil"))
local LocalPlayerController = require(parent:WaitForChild("LocalPlayerController"))
local BobbingUtil = require(utils:WaitForChild("BobbingUtil"))
local SharedSprings = require(Shared:WaitForChild("SharedSprings"))
local RaycastUtil = require(utils:WaitForChild("RaycastUtil"))
local CursorRecoilUtil = require(utils:WaitForChild("CursorRecoilUtil"))
local CameraShaker = require(CameraUtils:WaitForChild("CameraShaker"))
local Settings = require("@game/ReplicatedStorage/common/Settings")
local OutfitMorph = require(ReplicatedStorage.common:WaitForChild("OutfitMorph"))
local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)
local Fusion2 = require(game:GetService("ReplicatedStorage").Packages.Fusion)
local peek = Fusion2.peek
local CameraShakePresets = require(parent.CameraController.CameraUtils.CameraShaker.CameraShakePresets)

local CameraEvent = require(redEvents.Framework.CameraEvent)
local CameraShakeEvent = require(redEvents.Framework.CameraShakeEvent)
local keys = {}
local count = 0
local list2 = {}
local count2 = 0
local list3 = {}
local count3 = 0
local flag2 = false
local mouseIcons = {}
local vector2 = Vector2.new(0, 0)
local vector2_2 = Vector2.new(0, 0)
local cframe6 = CFrame.new(3, 1.5, 6, 1, 0, 0, 0, 1, 0, 0, 0, 1)
local cframe7 = CFrame.new(3, 1.5, 3)
local currentCFrame = cframe6
local cameraShakePresetsByArg = {}
local byArg = {}
local parents = {}
local vfxTagFor = OutfitMorph.VfxTagFor(LocalPlayer)

local zoomDistance = 0
local lastValue = false

local function getMaxZoom() -- 6 equivalent calls inferred from this helper
	local maxCameraDistance = peek(Settings.Camera.MaxCameraDistance)
	if GameState.Data.IsLobby then
		return maxCameraDistance * 1.3
	end

	return maxCameraDistance
end

local lastTime = 0

local function applyInputZoom(value: number) -- 5 equivalent calls inferred from this helper
	if next(LocalPlayerController.ThirdPersonLocks) then
		return
	end
	value = math.clamp(value, 0, getMaxZoom()) -- inferred equivalent call
	if (value >= 1) ~= (zoomDistance >= 1) and os.clock() - lastTime < 0.3 then
		return
	end
	zoomDistance = value
	LocalPlayerController.RequestThirdPerson = zoomDistance >= 1
end

local lastTime2 = 0
local lastTime3 = 0
local currentAiming = false

local priority = Enum.RenderPriority.Camera.Value + 1

local cframe8 = CFrame.new(0, 1.5, 0)

local function LerpAngle(p: number, p2: number, p3: number): number
	local v = (p2 - p + math.pi) % (2 * math.pi) - math.pi
	return p + v * p3
end

local function GetYAngle(cframe: CFrame): number
	return math.atan2(-cframe.LookVector.X, -cframe.LookVector.Z)
end

local function UpdateDirectionCircular(vector: Vector3, unit: Vector3, p: number, dt: number): Vector3 -- 1 equivalent call inferred from this helper
	local v = math.atan2(vector.Z, vector.X)
	local v3 = math.atan2(unit.Z, unit.X)

	local v4 = v3 - v
	v4 = (v4 + math.pi) % (2 * math.pi) - math.pi

	local angle = v + v4 * p * dt

	angle = (angle + 2 * math.pi) % (2 * math.pi)

	return Vector3.new(math.cos(angle), 0, math.sin(angle))
end

local vector3 = Vector3.zAxis

local CameraController = {}
CameraController.X = 0
CameraController.Y = 0
CameraController.FOV = 70
CameraController.Enabled = false
CameraController.LookInputLocks = {}

CameraController.AimCFrame = CFrame.new()
CameraController.CameraShaker = CameraShaker.new(Enum.RenderPriority.Camera.Value, "shakeOne")
CameraController.CameraShakerAlt = CameraShaker.new(Enum.RenderPriority.Camera.Value, "shakeTwo")

function CameraController:Init()
	TransparencyUtil:Init()
	MakeConnections()

	task.defer(function()
		local WeaponController = require(parent:WaitForChild("WeaponController"))
		WeaponController.GunFired:Connect(function()
			lastTime2 = os.clock()
		end)
	end)
end

function CameraController:GetCameraShakeCF()
	return cameraShakeCF
end

function CameraController:GetCameraBoneAngle()
	return cameraBoneAngle
end

function CameraController:NewRecoil(key)
	recoilUtils[key] = RecoilUtil.new(key)
	return recoilUtils[key]
end

function CameraController:SetCameraBone(p, p2)
	v = p
	v2 = p2
end

function CameraController:ForceTeleport(p)
	unseatCharacter(LocalPlayerController.character)
	LocalPlayerController.LastForceTeleportClock = os.clock()
	table.insert(list, p)
end

function CameraController:GetZoomDistance()
	return zoomDistance
end

function CameraController:GetMaxZoomDistance()
	return getMaxZoom() -- inferred equivalent call
end

function CameraController:SetZoomDistance(value: number)
	zoomDistance = math.clamp(value, 0, getMaxZoom()) -- inferred equivalent call
	LocalPlayerController.RequestThirdPerson = zoomDistance >= 1
end

function CameraController:SetMouseUnlocked(p: string, unlocked: boolean)
	local index = table.find(list2, p)
	if unlocked and not index then
		table.insert(list2, p)
		count2 += 1
	elseif not unlocked and index then
		table.remove(list2, index)
		count2 -= 1
	end
end

function CameraController:SetMouseLockPosition(x: string, flag: boolean)
	local index = table.find(list3, x)
	if flag and not index then
		table.insert(list3, x)
		count3 += 1
	elseif not flag and index then
		table.remove(list3, index)
		count3 -= 1
	end
end

function CameraController:SetLookInputLocked(key: string, locked: boolean)
	CameraController.LookInputLocks[key] = if locked then true else nil
end

function CameraController:MouseIconEnabled(key: string, unlocked: boolean, mouseIcon: string?)
	local index = table.find(keys, key)
	if unlocked and not index then
		mouseIcons[key] = mouseIcon
		UserInputService.MouseIcon = mouseIcon or ""
		table.insert(keys, key)
		count += 1
	elseif not unlocked and index then
		table.remove(keys, index)
		count -= 1

		mouseIcon = mouseIcons[key]
		if mouseIcon ~= nil and UserInputService.MouseIcon == mouseIcon then
			local found = false
			for i = #keys, 1, -1 do
				local key2 = keys[i]
				local mouseIcon2 = mouseIcons[key2]
				if mouseIcon2 then
					UserInputService.MouseIcon = mouseIcon2
					found = true
					break
				end
			end

			if not found then
				UserInputService.MouseIcon = ""
			end
		end
	end
end

function CameraController:SetMagnificationSensitivity(magnificationSensitivity: number)
	currentMagnificationSensitivity = magnificationSensitivity
end

function CameraController:GetMagnificationSensitivity()
	local currentWeapon = LocalPlayerController.CurrentWeapon
	return if currentWeapon and currentWeapon.Aiming then currentMagnificationSensitivity else 1
end

function CameraController:GetSensitivity()
	local currentWeapon = LocalPlayerController.CurrentWeapon
	if currentWeapon and currentWeapon.Aiming then
		return peek(Settings.Controls.AimingSensitivity)
	end
	return peek(Settings.Controls.Sensitivity)
end

function CameraController:ShouldGunRest(): boolean
	if not LocalPlayerController.ThirdPerson then
		return false
	end

	local currentWeapon = LocalPlayerController.CurrentWeapon
	if not currentWeapon then
		return false
	end

	if currentWeapon.Aiming then
		return false
	end

	local now = os.clock()
	local flag = now - lastTime2 < 2
	local flag3 = now - lastTime3 < 2

	return not flag and not flag3
end

local function adjustTouchPitchSensitivity(vector2: Vector2): Vector2
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return vector2
	end

	local eulerAnglesYXZ = currentCamera.CFrame:ToEulerAnglesYXZ()

	if vector2.Y * eulerAnglesYXZ >= 0 then
		return vector2
	end

	local remaining = 1 - (math.abs(eulerAnglesYXZ) * 2 / math.pi) ^ 0.75

	local y = remaining * 0.75 + 0.25

	return Vector2.new(1, y) * vector2
end

function CameraController:LookAt(tracking)
	if tracking == "s" then
		tracking = nil
	end

	CameraController.Tracking = tracking
	CameraController.TrackingEnd = os.clock() + 1
end

RunService.Heartbeat:Connect(function(_: number)
	local v = LocalPlayerController.ThirdPerson and not LocalPlayerController.CurrentWeapon
	local v3 = v and flag

	if not CameraController.Enabled then
		if count2 > 0 then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			UserInputService.MouseIconEnabled = count > 0
			flag2 = true
		elseif flag2 then
			if v then
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			else
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			end
			UserInputService.MouseIconEnabled = count > 0 or v
			flag2 = false
		end
		return
	end
	flag2 = false

	if count3 > 0 or v3 and (not SkillTreeMain.isSkillTreeOpen or not Fusion.peek(SkillTreeMain.isSkillTreeOpen)) then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
	elseif count2 <= 0 and not v then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	else
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
	UserInputService.MouseIconEnabled = count > 0 or v
end)

local flag3 = false

function CameraController:SetEnabled(enabled: boolean)
	if CameraController.Enabled == enabled then
		return
	end
	CameraController.Enabled = enabled
	if enabled and not flag3 then
		flag3 = true
		RunService:BindToRenderStep("CameraController", priority, function(dt)
			if not LocalPlayerController.States.IsDead then
				CurrentCamera.CameraType = Enum.CameraType.Scriptable
			end

			local currentWeapon = LocalPlayerController.CurrentWeapon

			local currentMagnificationSensitivity2 = 1
			local sensitivity

			if currentWeapon and currentWeapon.Aiming then
				currentMagnificationSensitivity2 = currentMagnificationSensitivity
				sensitivity = peek(Settings.Controls.AimingSensitivity)
			else
				sensitivity = peek(Settings.Controls.Sensitivity)
			end

			local currentVector2 = vector2
			local sum = currentVector2.X * UserGameSettings.MouseSensitivity * 9
				+ vector2_2.X * currentMagnificationSensitivity2
			local product = (currentVector2.Y * UserGameSettings.MouseSensitivity * 9 + vector2_2.Y)
				* currentMagnificationSensitivity2
				* UserGameSettings:GetCameraYInvertValue()
			local v = sum * sensitivity
			local v3 = product * sensitivity
			if next(CameraController.LookInputLocks) ~= nil then
				v = 0
				v3 = 0
			end
			vector2_2 = Vector2.new()

			local function normalizeAngle(x) -- 1 equivalent call inferred from this helper
				return (x + math.pi) % (2 * math.pi) - math.pi
			end

			CameraController.X = normalizeAngle((CameraController.X - v / 150 * 1) % (2 * math.pi)) -- inferred equivalent call
			CameraController.Y = math.clamp(CameraController.Y - v3 / 150 * 1, -1.4, 1.4)

			if LocalPlayerController.humanoid.Humanoid then
				LocalPlayerController.humanoid.Humanoid.AutoRotate = false
			end

			if
				LocalPlayerController.character
				and LocalPlayerController.hrp
				and LocalPlayerController.PhysBall._fullyInitialized
				and LocalPlayerController.PhysBall.chasis.Parent == LocalPlayerController.character
			then
				local alpha = math.clamp(dt * 10, 0.01, 1)
				local humanoid = LocalPlayerController.humanoid.Humanoid
				local sit = humanoid and (humanoid.Sit or humanoid.SeatPart ~= nil)
				local position = LocalPlayerController.hrp.Position

				if LocalPlayerController.PhysBall.isActive and not sit then
					position = LocalPlayerController.PhysBall.chasis.CFrame.p
				end

				CalculateAngles(position, alpha)

				cameraShakeCF = CameraController.CameraShaker:Update(dt)
				cframe3 = CameraController.CameraShakerAlt:Update(dt)
				CursorRecoilUtil:Update(dt, currentWeapon and currentWeapon.Aiming)

				local product2 = BobbingUtil.cameraBobCF
					* CFrame.Angles(rx, 0, springUtil.Position)
					* cframe2
					* cameraShakeCF
					* (cframe3 or CFrame.new())

				local product3 = cameraBoneAngle * CFrame.new() * cframe4

				cframe = cframe:Lerp(
					LocalPlayerController.States.Proning and CFrame.new(0, -1, 0) or CFrame.new(),
					alpha
				)

				local v4 = if LocalPlayerController.ThirdPerson and LocalPlayerController.hrp then 1 else 0
				local flag = v4 == 1
				local flag4 = flag ~= lastValue
				SharedSprings.TPSpring.Target = v4

				if flag4 then
					SharedSprings.TPSpring.Position = v4

					if flag then
						local lookVector = CFrame.Angles(0, CameraController.X, 0).LookVector
						vector3 = Vector3.new(lookVector.X, 0, lookVector.Z).Unit
					end
				end
				lastValue = flag

				local flag5 = false
				if SharedSprings.TPSpring.Position > 0.05 then
					if TransparencyUtil.TransparencyModifier == 1 then
						TransparencyUtil.TransparencyModifier = 0
						TransparencyUtil:Update()

						for k, parent in parents do
							k.Parent = parent
						end
					end

					flag5 = true
					if not LocalPlayerController.States.IsDead then
						CameraController.AimCFrame = CFrame.new(position)
							* CFrame.Angles(0, CameraController.X, 0)
							* CFrame.Angles(CameraController.Y, 0, 0)
							* CFrame.new(0, 1.5, 0):Lerp(currentCFrame, SharedSprings.TPSpring.Position)
							* product2

						CurrentCamera.CFrame = CameraController.AimCFrame * product3
					end

					local position2 = LocalPlayerController.hrp.Position + Vector3.new(0, 1.5, 0)

					local customRay = RaycastUtil.CustomRay(position2, CurrentCamera.CFrame.Position, true)

					if customRay.Instance and not LocalPlayerController.States.IsDead then
						local cframe9 = CurrentCamera.CFrame
							- (CurrentCamera.CFrame.Position - customRay.Position)
							+ (position2 - CurrentCamera.CFrame.Position).Unit

						CameraController.AimCFrame += cframe9.Position - CurrentCamera.CFrame.Position
						CurrentCamera.CFrame = cframe9
					end
				else
					if TransparencyUtil.TransparencyModifier == 0 then
						TransparencyUtil.TransparencyModifier = 1
						TransparencyUtil:Update()
						for k, _ in parents do
							k.Parent = game.ReplicatedStorage
						end
					end
					if not LocalPlayerController.States.IsDead then
						CameraController.AimCFrame = CFrame.new(position)
							* cframe8
							* cframe
							* CFrame.Angles(0, CameraController.X, 0)
							* CFrame.Angles(CameraController.Y, 0, 0)
							* CFrame.new(0, 0, 0)
								:Lerp(currentCFrame * CFrame.new(0, -1.5, 0), SharedSprings.TPSpring.Position)
							* product2

						CurrentCamera.CFrame = CameraController.AimCFrame * product3
					end
				end

				if
					not LocalPlayerController.ThirdPerson
					and LocalPlayerController.hrp
					and LocalPlayerController.hrp.Parent
					and not LocalPlayerController.hrp:GetAttribute("SuppressLocalCharacterColliders")
					and not LocalPlayerController.States.Proning
				then
					if not (headCol and headCol.Parent and weld.Parent and weld.Parent.Parent) then
						if weld and weld.Parent and not weld.Parent.Parent then
							weld.Parent:Destroy()
						end

						if headCol then
							headCol:Destroy()
						end
						if weld then
							weld:Destroy()
						end
						headCol = Resources.Collision:Clone()
						canCollide = headCol.CanCollide
						headCol.CanCollide = false
						endTime = 0

						weld = Instance.new("Weld")
						weld.Part0 = LocalPlayerController.hrp.Parent.Head
						weld.Part1 = headCol
						weld.Parent = weld.Part0
						weld.C0 = weld.C0 * CFrame.new(0, -1, -1.5)

						headCol.Name = "HeadCol"
						headCol.Parent = workspace.Ignore
					end
					if headCol.Parent == Resources then
						headCol.Parent = workspace.Ignore
					end

					if canCollide and not headCol.CanCollide and os.clock() >= endTime then
						local part0 = weld.Part0
						local assemblyRootPart = part0.AssemblyRootPart
						overlapParams.CollisionGroup = headCol.CollisionGroup
						overlapParams.FilterDescendantsInstances = { LocalPlayerController.character, headCol }
						local found = false

						for _, v5 in workspace:GetPartBoundsInBox(
							part0.CFrame * weld.C0 * weld.C1:Inverse(),
							headCol.Size,
							overlapParams
						) do
							if v5.AssemblyRootPart ~= assemblyRootPart then
								found = true
								break
							end
						end
						if found then
							endTime = os.clock() + 0.1
						else
							headCol.CanCollide = true
						end
					end
				elseif headCol then
					headCol.CanCollide = false
					endTime = 0
					headCol.Parent = Resources
				end

				if #list > 0 then
					local item = list[1]
					local cframe9
					if typeof(item) == "Vector3" then
						cframe9 = CFrame.new(item) * LocalPlayerController.PhysBall.chasis.CFrame.Rotation
					elseif typeof(item) == "CFrame" then
						cframe9 = item
						local lookVector = cframe9.LookVector
						local vector3_2 = Vector3.new(lookVector.X, 0, lookVector.Z)
						if vector3_2.Magnitude > 0.0001 then
							vector3_2 = vector3_2.Unit

							CameraController.X = math.atan2(-vector3_2.X, -vector3_2.Z)
							vector3 = vector3_2
						end
					end
					position = cframe9.Position

					LocalPlayerController.character:PivotTo(cframe9)
					local chasis = LocalPlayerController.PhysBall.chasis
					chasis.CFrame = cframe9
					chasis.AssemblyLinearVelocity = Vector3.zero
					chasis.AssemblyAngularVelocity = Vector3.zero
					table.remove(list, 1)
				end

				local moveDirection = Vector3.new()
				if LocalPlayerController.humanoid.Humanoid then
					moveDirection = LocalPlayerController.humanoid.Humanoid.MoveDirection
				end

				local aiming = currentWeapon and currentWeapon.Aiming
				if currentAiming and not aiming then
					lastTime3 = os.clock()
				end
				currentAiming = aiming

				local now = os.clock()
				local flag6 = now - lastTime2 < 1.5
				local flag7 = now - lastTime3 < 1.5
				local v5 = aiming or flag6 or flag7
				local sprinting = flag5
					and (
						LocalPlayerController.States.Sprinting
						or LocalPlayerController.States.Jogging
						or not LocalPlayerController.CurrentWeapon
						or not v5
					)

				local unit
				local v6 = 5

				if not flag5 then
					cframe5 = CFrame.Angles(0, CameraController.X, 0)
				else
					if sprinting then
						if moveDirection.Magnitude > 0.1 then
							unit = moveDirection.Unit
						end
					else
						local cframe9 = CFrame.Angles(0, CameraController.X, 0)
						local lookVector = cframe9.LookVector
						unit = Vector3.new(lookVector.X, 0, lookVector.Z).Unit
						v6 = 10
					end

					if unit then
						vector3 = UpdateDirectionCircular(vector3, unit, dt, v6) -- inferred equivalent call
					end

					local cframe9 = CFrame.new(Vector3.zero, vector3)
					cframe5 = cframe9
				end

				if not sit then
					LocalPlayerController.hrp.CFrame = CFrame.new(position)
						* cframe5
						* (LocalPlayerController.PhysBall.slideVector or CFrame.new())
						* (LocalPlayerController.ProneCF or CFrame.new())
				end

				if LocalPlayerController.PhysBall then
					LocalPlayerController.PhysBall:update(dt)
				end

				currentPosition = position

				local v7 = if peek(Settings.Camera.ScrollWheelZoom) then zoomDistance else getMaxZoom() -- inferred equivalent call
				local cframe9

				if v7 >= 1 then
					local clamped = math.clamp(v7 / getMaxZoom(), 0, 1) -- inferred equivalent call
					local x = 0
					if currentWeapon then
						x = (1 - clamped * 0.1) * 2

						if LocalPlayerController.ThirdPersonSide < 0 then
							x = -x
						end
					end

					local z = currentWeapon and currentWeapon.Aiming and math.max(v7 * 0.5, 1) or v7

					cframe9 = CFrame.new(x, 1.5, z)
				else
					cframe9 = currentWeapon and currentWeapon.Aiming and cframe7 or cframe6

					if currentWeapon and LocalPlayerController.ThirdPersonSide < 0 then
						cframe9 *= CFrame.new(-4, 0, 0)
					end
				end

				if flag4 then
					currentCFrame = cframe9
				else
					currentCFrame = currentCFrame:Lerp(cframe9, alpha)
				end

				local v8 = peek(Settings.Graphics.BaseFOV) * 0.8
				if currentWeapon and currentWeapon.Config and currentWeapon.Config.AimFOVMultiplier then
					v8 *= currentWeapon.Config.AimFOVMultiplier
				end
				local v9 = currentWeapon and currentWeapon.Aiming and v8 or peek(Settings.Graphics.BaseFOV)
				CurrentCamera.FieldOfView = Lerp(CurrentCamera.FieldOfView, v9, alpha)

				if CameraController.Tracking then
					local v10
					if type(CameraController.Tracking) == "userdata" and CameraController.Tracking:IsA("BasePart") then
						v10 = CameraController.Tracking.Position
					else
						v10 = CameraController.Tracking
					end

					local difference = CurrentCamera.CFrame.Position - v10
					local v11 = math.atan2(difference.X, difference.Z)
					local clamped = math.clamp(-math.asin(difference.Y / difference.Magnitude), -1.4, 1.4)

					local timeLeft = CameraController.TrackingEnd - os.clock()

					local lerpedAlpha = Lerp(alpha, alpha * 5, math.clamp(1 - timeLeft / 1, 0, 1))

					CameraController.X = Lerp(CameraController.X, v11, lerpedAlpha)
					CameraController.Y = Lerp(CameraController.Y, clamped, lerpedAlpha)
				end
			end
		end)
	elseif not enabled and flag3 then
		flag3 = false
		RunService:UnbindFromRenderStep("CameraController")
	end
end

function CameraController:Shake(...)
	local args = { ... }
	local arg = args[1]
	if arg == "Sustained" then
		local arg2 = args[2]
		local fadeInDuration = args[4] or 0.3

		if args[3] then
			local cameraShakePreset = CameraShakePresets[arg2]
			cameraShakePresetsByArg[arg2] = cameraShakePreset
			cameraShakePreset.fadeInDuration = fadeInDuration
			CameraController.CameraShakerAlt:ShakeSustain(cameraShakePreset)
		elseif cameraShakePresetsByArg[arg2] then
			cameraShakePresetsByArg[arg2]:StartFadeOut(fadeInDuration)
			cameraShakePresetsByArg[arg2] = nil
		end
	elseif arg == "Duration" then
		local cameraShakePreset = CameraShakePresets[args[2]]
		local arg2 = args[3] or 1

		cameraShakePreset.fadeInDuration = args[4] or 0.3
		CameraController.CameraShakerAlt:ShakeSustain(cameraShakePreset)
		task.wait(arg2)
		cameraShakePreset:StartFadeOut(args[5] or 0.3)
	elseif arg == "Single" then
		local cameraShakePreset = CameraShakePresets[args[2]]
		CameraController.CameraShakerAlt:Shake(cameraShakePreset)
	elseif arg == "SingleCustom" then
		local arg2, arg3 = args[2] or 1, args[3] or 1
		local arg4, arg5, arg6, arg7 = args[4], args[5], args[6], args[7]
		CameraController.CameraShakerAlt:ShakeOnce(
			arg2,
			arg3,
			arg4,
			arg5,
			arg6,
			arg7
		)
	elseif arg == "SustainedCustom" then
		local arg2, arg3, arg4 = args[2] or "custom", args[4] or 1, args[5] or 1
		local arg5, arg6, arg7, arg8 = args[6], args[7], args[8], args[9]
		if args[3] and not byArg[arg2] then
			local result = CameraController.CameraShakerAlt:StartShake(
				arg3,
				arg4,
				arg5,
				arg7,
				arg8
			)
			local list = { result, arg6 }
			byArg[arg2] = list
			local arg9 = args[10]
			if typeof(arg9) == "number" and arg9 > 0 then
				task.delay(arg9, function()
					if byArg[arg2] == list then
						CameraController:Shake("SustainedCustom", arg2, false)
					end
				end)
			end
		elseif byArg[arg2] then
			byArg[arg2][1]:StartFadeOut(byArg[arg2][2])
			byArg[arg2] = nil
		end
	end
end

function CalculateAngles(position: Vector3, alpha: number)
	local vector = position - (currentPosition or position)
	if vector.Magnitude > 1 then
		vector = position - position
	end

	local dot = vector:Dot(CurrentCamera.CFrame.RightVector)
	if dot > 0.1 or dot < 0.1 then
		springUtil.Target = -0.1 * dot
	else
		springUtil.Target = 0
	end

	rx = Lerp(rx, SharedSprings.YawSpring.Position, alpha)

	local value, value2, rz = 0, 0, 0
	for k, recoilUtil in recoilUtils do
		value += recoilUtil.ImpulsePitch.p
		value2 += recoilUtil.ImpulseYaw.p
		rz += recoilUtil.ImpulseRoll.p
		if k.IsDestroyed then
			recoilUtils[k] = nil
		end
	end
	value = math.clamp(value, -100, 100)
	value2 = math.clamp(value2, -100, 100)
	rz = math.clamp(rz, -100, 100)

	local recoilMult = Fusion.peek(SkillTreeData.RecoilMult)

	cframe2 = cframe2:lerp(CFrame.Angles(value * 0.5 * recoilMult, value2 * 0.15 * recoilMult, rz), alpha)

	if v and v2 then
		cameraBoneAngle = v2.Transform:Lerp(CFrame.new(), SharedSprings.EquipSpring.Position)
		if v2.Name ~= "Camera" then
			local rx2, ry, rz2 = cameraBoneAngle:toEulerAnglesXYZ()
			cameraBoneAngle = CFrame.Angles(rx2 * 0.05, ry * 0.03, rz2 * 0.015)
				:Lerp(CFrame.new(), SharedSprings.EquipSpring.Position)
		end
	else
		cameraBoneAngle = cameraBoneAngle:lerp(CFrame.new(), alpha)
	end

	local currentWeapon = LocalPlayerController.CurrentWeapon
	if currentWeapon and currentWeapon.Reloading and currentWeapon.Viewmodel then
		local viewmodel = currentWeapon.Viewmodel
		if viewmodel.HRPADSAttachment and viewmodel._idleAimRelCF then
			local cframe = viewmodel.PrimaryPart.CFrame * viewmodel._idleAimRelCF:Inverse()
			local aimpartCFrame = viewmodel.Aimpart.CFrame
			local localCFrame = cframe:ToObjectSpace(aimpartCFrame)
			local v3 = if v2 then 0 else 0.02
			local reloadCameraMultiplier = currentWeapon.Config.ReloadCameraMultiplier or v3

			local rx2, ry, rz2 = localCFrame:ToEulerAnglesYXZ()
			local vector_2 = Vector3.new(ry, rx2, -rz2) * reloadCameraMultiplier

			cframe4 = cframe4:Lerp(CFrame.Angles(vector_2.Y, vector_2.X, vector_2.Z), alpha)
		else
			cframe4 = cframe4:Lerp(CFrame.new(), alpha)
		end
	else
		cframe4 = cframe4:Lerp(CFrame.new(), alpha)
	end
end

function Lerp(p, alpha, t)
	return p * (1 - t) + alpha * t
end

local function thumbstickCurve(value: number): number
	local v = (math.abs(value) - 0.1) / 0.9

	local value2 = (math.exp(v * 2) - 1) / 6.38905609893065

	return math.sign(value) * math.clamp(value2, 0, 1)
end

local function thumbstick(_, _, p)
	local position = p.Position
	vector2 = Vector2.new(thumbstickCurve(position.X), -thumbstickCurve(position.Y))
	return Enum.ContextActionResult.Pass
end

ContextActionService:BindActionAtPriority(
	"Testzsd",
	thumbstick,
	false,
	Enum.ContextActionPriority.High.Value,
	Enum.KeyCode.Thumbstick2
)

function MakeConnections()
	CleanConnections()
	table.insert(
		connections,
		UserInputService.InputChanged:connect(function(input, gameProcessed)
			if not CameraController.Enabled then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				vector2_2 = Vector2.new(input.Delta.X, input.Delta.Y)
				springUtil.Position -= input.Delta.X * 0.0002
			elseif input.UserInputType == Enum.UserInputType.MouseWheel then
				if peek(Settings.Camera.ScrollWheelZoom) and not gameProcessed then
					local z = input.Position.Z
					applyInputZoom(zoomDistance - z * 1.5) -- inferred equivalent call
				end
			elseif input.UserInputType == Enum.UserInputType.Touch then
				if IsInThumbstickArea(input.Position) then
					if positions[input] then
						positions[input] = nil
						currentDistance = nil
						sum = 0
					end
					return
				end

				if positions[input] then
					positions[input] = input.Position
				end

				local count = 0
				local positions2 = {}
				for _, position in positions do
					count += 1
					table.insert(positions2, position)
				end

				if count == 2 and peek(Settings.Camera.PinchToZoom) then
					local distance = (positions2[1] - positions2[2]).Magnitude

					if currentDistance then
						local difference = currentDistance - distance
						sum += difference

						while math.abs(sum) >= 50 do
							if sum > 0 then
								applyInputZoom(zoomDistance + 1.5) -- inferred equivalent call
								sum -= 50
							else
								applyInputZoom(zoomDistance - 1.5) -- inferred equivalent call
								sum += 50
							end
						end
					end

					currentDistance = distance
				end
			end
		end)
	)

	table.insert(
		connections,
		UserInputService.InputBegan:connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				flag = true
			end

			if not gameProcessed and peek(Settings.Camera.ScrollWheelZoom) then
				if input.KeyCode == Enum.KeyCode.I then
					applyInputZoom(zoomDistance - 1.5) -- inferred equivalent call
				elseif input.KeyCode == Enum.KeyCode.O then
					applyInputZoom(zoomDistance + 1.5) -- inferred equivalent call
				end
			end

			if input.UserInputType == Enum.UserInputType.Touch and not IsInThumbstickArea(input.Position) then
				positions[input] = input.Position
			end
		end)
	)

	table.insert(
		connections,
		UserInputService.InputEnded:connect(function(input, _)
			if input.KeyCode == Enum.KeyCode.Thumbstick2 then
				vector2 = Vector2.new()
			end

			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				flag = false
			end

			if input.UserInputType == Enum.UserInputType.Touch then
				positions[input] = nil

				currentDistance = nil
				sum = 0
			end
		end)
	)
end

function CleanConnections()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
end

Settings.OpenChanged:Connect(function(unlocked: boolean)
	CameraController:MouseIconEnabled("Settings", unlocked)
	CameraController:SetMouseUnlocked("Settings", unlocked)
end)

LocalPlayerController.CharacterChanged:Connect(function(flag)
	if flag then
		local lookVector = CFrame.Angles(0, CameraController.X, 0).LookVector
		vector3 = Vector3.new(lookVector.X, 0, lookVector.Z).Unit
	end
end)

LocalPlayerController.ThirdPersonChanged:Connect(function(flag: boolean)
	lastTime = os.clock()
	if flag and zoomDistance < 1 then
		zoomDistance = getMaxZoom() -- inferred equivalent call
	elseif not flag and zoomDistance >= 1 then
		zoomDistance = 0
	end
end)

CameraEvent:SetClientListener(function(p)
	if p and p.Type == "SetEnabled" then
		CameraController:SetEnabled(p.Enabled)
	end
end)

CollectionService:GetInstanceAddedSignal(vfxTagFor):Connect(function(instance)
	local v = 10
	repeat
		v -= task.wait()
	until instance.Parent or v <= 0
	if instance.Parent then
		print(instance.Parent)
	else
		print("cannot resolve vfx parent of", instance)
	end

	parents[instance] = instance.Parent
end)

CollectionService:GetInstanceRemovedSignal(vfxTagFor):Connect(function(instance)
	parents[instance] = nil
end)

if
	game.ReplicatedStorage:FindFirstChild("Remotes")
	and game.ReplicatedStorage.common.Remotes:FindFirstChild("CameraShake")
then
	game.ReplicatedStorage.common.Remotes.CameraShake.OnClientEvent:Connect(function(...)
		CameraController:Shake(...)
	end)
end

CameraShakeEvent:SetClientListener(function(list)
	CameraController:Shake(unpack(list))
end)

return CameraController