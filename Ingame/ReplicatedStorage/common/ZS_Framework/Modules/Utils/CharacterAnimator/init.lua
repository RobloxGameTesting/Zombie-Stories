local Util = require(script:WaitForChild("Util"))
local R6IK = require(script:WaitForChild("R6IK"))
local SpringUtil = require(script.Parent:WaitForChild("SpringUtil"))

local animations = script:FindFirstChild("animations")

local CurrentCamera = workspace.CurrentCamera

local function UpdateC0IfChanged(joint, c0: CFrame, flag: boolean?): boolean
	local c0_2 = joint.C0
	local maxDistance = if flag then 0.001 else 0.005
	local v = if flag then 0.001 else 0.005
	local distance = (c0.Position - c0_2.Position).Magnitude
	if maxDistance < distance then
		joint.C0 = c0
		return true
	end

	local remaining = 1 - c0_2.LookVector:Dot(c0.LookVector)
	local remaining2 = 1 - c0_2.UpVector:Dot(c0.UpVector)
	if v < remaining or v < remaining2 then
		joint.C0 = c0
		return true
	end

	return false
end

local CharacterAnimator = {}
CharacterAnimator.__index = CharacterAnimator

function CharacterAnimator.new(character, isLocalPlayer: boolean, flag: boolean?)
	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
	if not humanoid or not humanoid:IsA("Humanoid") then
		warn("[CharacterAnimator] Cannot initialize without a Humanoid:", character:GetFullName())
		return nil
	end
	if humanoid.RigType ~= Enum.HumanoidRigType.R6 then
		warn("[CharacterAnimator] Procedural animation only supports R6; skipping rig:", humanoid.RigType.Name)
		return nil
	end

	local self = setmetatable({}, CharacterAnimator)

	self.character = character
	self.isLocalPlayer = isLocalPlayer
	self.isLobby = workspace.Values:FindFirstChild("IsLobby") ~= nil and workspace.Values.IsLobby.Value
	self.isDestroyed = false

	local success, result = pcall(function()
		return R6IK.New(character, isLocalPlayer)
	end)

	if not success then
		warn("[CharacterAnimator] Failed to initialize IK:", result)
		return nil
	end

	self.ik = result
	self.hrp = self.ik.HumanoidRootPart
	self.torso = self.ik.Torso

	self.Humanoid = humanoid

	self.cycle = 0
	self.cycleStep = 0.18
	self.cycleReturnStep = 0.22
	self.cycleOffset = 1
	self.maxSpeed = 16

	self.lookMax = 1.32
	self.lookMaxDist = 0.6

	self.lastPosition = nil
	self.currentDirection = Vector3.new(0, 0, 10)
	self.oldOrientation = nil

	self.lastUpdate = os.clock()
	self.lastLegUpdate = os.clock()
	self.shuffleStart = os.clock()
	self.shuffleEnd = os.clock()
	self.lastMovingTime = 0

	self.RootJointTransform = CFrame.new()
	self.RootJointLeanCF = CFrame.new()

	self.forwardSpring = SpringUtil.new(0)
	self.forwardSpring.Speed = 6
	self.forwardSpring.Damper = 0.6

	self.rightSpring = SpringUtil.new(0)
	self.rightSpring.Speed = 6
	self.rightSpring.Damper = 0.6

	self.aimTwist = SpringUtil.new(0)
	self.aimTwist.Speed = 9
	self.aimTwist.Damper = 0.9

	self.lookPitch = SpringUtil.new(0)
	self.lookPitch.Speed = 12
	self.lookPitch.Damper = 0.85

	self.larmNormal = SpringUtil.new(1)
	self.larmNormal.Speed = 8
	self.larmNormal.Damper = 0.85
	self.larmNormal.Target = 1
	self.larmNormalStart = CFrame.new()

	self.rarmNormal = SpringUtil.new(1)
	self.rarmNormal.Speed = 8
	self.rarmNormal.Damper = 0.85
	self.rarmNormal.Target = 1
	self.rarmNormalStart = CFrame.new()

	self.larmNormalTF = SpringUtil.new(1)
	self.larmNormalTF.Speed = 12
	self.larmNormalTF.Damper = 0.9
	self.larmNormalTF.Target = 1

	self.rarmNormalTF = SpringUtil.new(1)
	self.rarmNormalTF.Speed = 12
	self.rarmNormalTF.Damper = 0.9
	self.rarmNormalTF.Target = 1

	self.armDirection = 0

	self.legVars = {}

	self.isMoving = false
	self.locomotionSuspended = flag == true
	self.externalLocomotion = flag == true
	self.doingShuffle = false
	self.stoodStill = true
	self.hadRaycastResult = false

	self.isSprinting = false
	self.isJogging = false
	self.isProning = false
	self.isCrouching = false
	self.isSliding = false
	self.isDiving = false
	self.isClimbing = false
	self.isAiming = false
	self.isGrounded = true
	self.isDowned = false
	self.isDead = false

	self.ikEnabled = true

	self.lookPoint = Vector3.zero

	self.runWeight = SpringUtil.new(0)
	self.runWeight.Speed = 8
	self.runWeight.Damper = 0.9

	self:setupAnimator()

	self.raycastParams = nil

	self.cachedFloorY = nil
	self.lastRaycastPos = nil

	return self
end

function CharacterAnimator:SetRaycastParams(raycastParams)
	self.raycastParams = raycastParams
end

function CharacterAnimator:setupAnimator()
	if not animations then
		warn("[CharacterAnimator] No animations folder found")
		return
	end

	self.animator = self.Humanoid:FindFirstChildOfClass("Animator")
	if not self.animator then
		self.animator = Instance.new("Animator")
		self.animator.Parent = self.Humanoid
	end

	self.animTracks = {}

	local run = animations:FindFirstChild("run")
	local jump = animations:FindFirstChild("jump")
	local fall = animations:FindFirstChild("fall")
	local climb = animations:FindFirstChild("climb")

	if not self.externalLocomotion and run and run:IsA("Animation") then
		self.animTracks.run = self.animator:LoadAnimation(run)
		self.animTracks.run.Priority = Enum.AnimationPriority.Movement
		self.animTracks.run.Looped = true
	elseif not self.externalLocomotion then
		warn("[CharacterAnimator] Run animation not found or invalid")
	end

	if jump and jump:IsA("Animation") then
		self.animTracks.jump = self.animator:LoadAnimation(jump)
		self.animTracks.jump.Priority = Enum.AnimationPriority.Action
		self.animTracks.jump.Looped = false
	end

	if fall and fall:IsA("Animation") then
		self.animTracks.fall = self.animator:LoadAnimation(fall)
		self.animTracks.fall.Priority = Enum.AnimationPriority.Action
		self.animTracks.fall.Looped = true
	end

	if climb and climb:IsA("Animation") then
		self.animTracks.climb = self.animator:LoadAnimation(climb)
		self.animTracks.climb.Priority = Enum.AnimationPriority.Action
		self.animTracks.climb.Looped = true
	end

	local walk = animations:FindFirstChild("walk")
	local idle = animations:FindFirstChild("idle")

	if not self.externalLocomotion and walk and walk:IsA("Animation") then
		self.animTracks.walk = self.animator:LoadAnimation(walk)
		self.animTracks.walk.Priority = Enum.AnimationPriority.Movement
		self.animTracks.walk.Looped = true
	end

	if not self.externalLocomotion and idle and idle:IsA("Animation") then
		self.animTracks.idle = self.animator:LoadAnimation(idle)
		self.animTracks.idle.Priority = Enum.AnimationPriority.Idle
		self.animTracks.idle.Looped = true
		self.animTracks.idle:Play()
	end

	self._isFalling = false
	self._isJumping = false

	self._connections = {}

	table.insert(
		self._connections,
		self.Humanoid.Jumping:Connect(function()
			self._isJumping = true
			if self.animTracks.jump then
				self.animTracks.jump:Play(0.1)
			end
		end)
	)

	table.insert(
		self._connections,
		self.Humanoid.StateChanged:Connect(function(_, newState)
			if newState == Enum.HumanoidStateType.Freefall then
				if not self._isFalling then
					self._isFalling = true
					if self.animTracks.jump then
						self.animTracks.jump:Stop(0.1)
					end
					if self.animTracks.fall then
						self.animTracks.fall:Play(0.2)
					end
				end
			elseif
				(newState == Enum.HumanoidStateType.Landed or newState == Enum.HumanoidStateType.Running)
				and (self._isFalling or self._isJumping)
			then
				self._isFalling = false
				self._isJumping = false
				if self.animTracks.jump then
					self.animTracks.jump:Stop(0.1)
				end
				if self.animTracks.fall then
					self.animTracks.fall:Stop(0.2)
				end
			end
		end)
	)
end

function CharacterAnimator:SetState(states)
	if not states then
		return
	end

	self.States = states

	self.isSprinting = states.Sprinting or false
	self.isJogging = states.Jogging or false
	self.isProning = states.Proning or false
	self.isCrouching = states.Crouching or false
	self.isSliding = states.Sliding or false
	self.isDiving = states.Diving or false
	self.isAiming = states.Aiming or false
	self.isGrounded = not self.Humanoid or self.Humanoid.FloorMaterial ~= Enum.Material.Air
	self.isClimbing = self.Humanoid and self.Humanoid:GetState() == Enum.HumanoidStateType.Climbing or false
	self.isDowned = states.IsDowned or false
	self.isDead = states.IsDead or false
end

function CharacterAnimator:SetLocomotionSuspended(locomotionSuspended: boolean)
	self.locomotionSuspended = locomotionSuspended
end

function CharacterAnimator:SetLookPoint(lookPoint: Vector3)
	self.lookPoint = lookPoint
end

function CharacterAnimator:SetYaw(directYaw: number)
	self.directYaw = directYaw
end

function CharacterAnimator:Heartbeat(_: number) end

local function resetLegsForAnimation(state) -- 2 equivalent calls inferred from this helper
	if state._legsResetForAnimation then
		return
	end
	state._legsResetForAnimation = true
	state.ik.Motor6Ds["Left Hip"].C0 = state.ik.C0s["Left Hip"]
	state.ik.Motor6Ds["Right Hip"].C0 = state.ik.C0s["Right Hip"]
	state.cachedFloorY = nil
	state.lastRaycastPos = nil
	if state.externalLocomotion then
		table.clear(state.legVars)
		state.doingShuffle = false
		state.hadRaycastResult = false
	end
end

function CharacterAnimator:UpdateStepped(dt: number)
	if self.isDestroyed then
		return
	end
	if not self.character.Parent or not self.hrp.Parent or not self.torso.Parent then
		return
	end

	if not self.ikEnabled then
		return
	end

	if self.isProning or self.isSliding or self.isDiving or self.isClimbing or self.isDowned or self.isDead then
		if self.ik.Motor6Ds.Neck.C0 ~= self.ik.C0s.Neck then
			self.ik.Motor6Ds.Neck.C0 = self.ik.C0s.Neck
		end
		return
	end

	local alpha = math.clamp(dt * 20, 0, 1)

	local cframe = CFrame.new(0, 0, math.sin(self.cycle) * 0.01)

	if self.isMoving and self.cycle > 0 then
		local cframe2 = cframe * CFrame.Angles(0, 0, math.sin(self.cycle) * 0.08)
		cframe = cframe2 * CFrame.new(0, 0, math.sin(self.cycle * self.cycleOffset) * 0.1)
	end

	self.aimTwist.Target = if self.isAiming then 1 else 0

	cframe *= CFrame.new():Lerp(CFrame.Angles(0, 0, math.rad(-35)), self.aimTwist.Position)

	local neck = self.ik.Motor6Ds.Neck
	local c0sNeck = self.ik.C0s.Neck

	local lerped = CFrame.new():Lerp(CFrame.Angles(0, 0, math.rad(35)), self.aimTwist.Position)

	local position = 0
	local v = 0

	if self.lookPoint and self.lookPoint ~= Vector3.zero and not self.isLocalPlayer then
		local head = self.ik.Head
		local hrpCFrame = self.hrp.CFrame

		local distance = (head.CFrame.Position - self.lookPoint).Magnitude
		local dy = head.CFrame.Y - self.lookPoint.Y

		local target = -math.atan(dy / distance)
		self.lookPitch.Target = target
		position = self.lookPitch.Position

		if self.directYaw and self.directYaw ~= 0 then
			v = self.directYaw * 0.8
		else
			local direction = (self.lookPoint - head.Position).Unit
			v = direction:Cross(hrpCFrame.LookVector).Y * 0.8
		end
	elseif self.isLocalPlayer then
		local target = CurrentCamera.CFrame:ToEulerAnglesYXZ()
		self.lookPitch.Target = target
		position = self.lookPitch.Position

		local hrpCFrame = self.hrp.CFrame
		local unit = (CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
		local unit2 = (hrpCFrame.LookVector * Vector3.new(1, 0, 1)).Unit
		v = unit:Cross(unit2).Y * 0.8
	end

	if position ~= 0 or v ~= 0 then
		local rx = position * 0.6
		local rx2 = -position * 0.4

		local remaining = 1 - self.aimTwist.Position * 0.9
		local ry = -v * remaining

		local cframe2 = CFrame.Angles(rx, ry, 0)
		local c0 = neck.C0:Lerp(cframe2 * c0sNeck, 0.25).Rotation + c0sNeck.Position

		if not neck.C0:FuzzyEq(c0, 0.0001) then
			neck.C0 = c0
		end

		neck.Transform *= lerped

		local cframe3 = CFrame.Angles(rx2, 0, 0)
		cframe *= cframe3
	else
		neck.Transform *= lerped
	end

	local cframe2
	if self.isAiming then
		cframe2 = CFrame.new()
	else
		cframe2 = CFrame.Angles(math.rad(4) * self.forwardSpring.Position, math.rad(4) * -self.rightSpring.Position, 0)
	end
	self.RootJointLeanCF = self.RootJointLeanCF:Lerp(cframe2, alpha)

	cframe *= self.RootJointLeanCF
	self.RootJointTransform = self.RootJointTransform:Lerp(cframe, alpha)

	local alpha2 = 1 - self.runWeight.Position
	if alpha2 > 0.01 then
		local lerped2 = CFrame.new():Lerp(self.RootJointTransform, alpha2)
		self.ik.Motor6Ds.RootJoint.Transform *= lerped2
	end

	local leftShoulder = self.ik.Motor6Ds["Left Shoulder"]
	local rightShoulder = self.ik.Motor6Ds["Right Shoulder"]

	if not self.leftArmControlledByViewmodel then
		local transform = leftShoulder.Transform
		leftShoulder.Transform = CFrame.new():Lerp(transform, self.larmNormalTF.Position)
	end
	if not self.rightArmControlledByViewmodel then
		local transform = rightShoulder.Transform
		rightShoulder.Transform = CFrame.new():Lerp(transform, self.rarmNormalTF.Position)
	end
end

function CharacterAnimator:UpdateDistantAnimation(isMoving: boolean, magnitude: number)
	local walk = self.animTracks and self.animTracks.walk
	local idle = self.animTracks and self.animTracks.idle

	if isMoving and magnitude > 2 then
		if walk and not walk.IsPlaying then
			walk:Play(0.2)
		end
		if idle and idle.IsPlaying then
			idle:Stop(0.2)
		end

		if walk then
			walk:AdjustSpeed(math.clamp(magnitude / 16, 0.5, 1.5))
		end
	else
		if idle and not idle.IsPlaying then
			idle:Play(0.2)
		end
		if walk and walk.IsPlaying then
			walk:Stop(0.2)
		end
	end
	resetLegsForAnimation(self) -- inferred equivalent call
end

function CharacterAnimator:UpdateRenderStepped(value: number, p: number?)
	if self.isDestroyed then
		return
	end
	if not self.character.Parent or not self.hrp.Parent or not self.torso.Parent then
		return
	end

	local now = os.clock()
	if self._lastRenderTime and now - self._lastRenderTime < 0.001 then
		return
	end
	self._lastRenderTime = now

	if
		self.isProning
		or self.isSliding
		or self.isDiving
		or self.isCrouching
		or self.isClimbing
		or self.isDowned
		or self.isDead
	then
		if not self._limbsReset then
			self._limbsReset = true
			self.cycle = 0

			local run = self.animTracks and self.animTracks.run
			if run and run.IsPlaying then
				run:Stop(0.2)
				self._wasRunning = false
			end
			local walk = self.animTracks and self.animTracks.walk
			if walk and walk.IsPlaying then
				walk:Stop(0.2)
			end

			local climb = self.animTracks and self.animTracks.climb
			if self.isClimbing and climb and not climb.IsPlaying then
				climb:Play(0.2)
			end

			self.ik.Motor6Ds["Left Hip"].C0 = self.ik.C0s["Left Hip"]
			self.ik.Motor6Ds["Right Hip"].C0 = self.ik.C0s["Right Hip"]

			self.ik.Motor6Ds.Neck.C0 = self.ik.C0s.Neck

			self.ik.Motor6Ds["Left Shoulder"].C0 = self.ik.C0s["Left Shoulder"]
			self.ik.Motor6Ds["Right Shoulder"].C0 = self.ik.C0s["Right Shoulder"]
			self.ik.Motor6Ds["Left Shoulder"].C1 = self.ik.C1s["Left Shoulder"]
			self.ik.Motor6Ds["Right Shoulder"].C1 = self.ik.C1s["Right Shoulder"]

			for _, legVar in self.legVars do
				legVar.finalGoal = nil
				legVar.cachedHipC0 = nil
				legVar.oldGoal = nil
				legVar.rotateDelta = 0
			end
			self.doingShuffle = false

			self.cachedFloorY = nil
			self.lastRaycastPos = nil
		end

		if self.isClimbing then
			local climb = self.animTracks and self.animTracks.climb
			if climb and climb.IsPlaying then
				local assemblyLinearVelocity = self.hrp.AssemblyLinearVelocity
				local y = math.abs(assemblyLinearVelocity.Y)
				if y > 0.5 then
					climb:AdjustSpeed(y / 8)
				else
					climb:AdjustSpeed(1e-7)
				end
			end
		end
		return
	end

	if self._limbsReset then
		local climb = self.animTracks and self.animTracks.climb
		if climb and climb.IsPlaying then
			climb:Stop(0.2)
		end
	end
	self._limbsReset = false

	local clamped = math.clamp(value, 0.001, 0.1)
	local v = clamped * 60

	local clamped2 = math.clamp(clamped * 10, 0, 1)

	local cframe = self.torso.CFrame
	local hrpCFrame = self.hrp.CFrame
	local position = hrpCFrame.Position

	local orientation = self.hrp.Orientation
	if not self.oldOrientation then
		self.oldOrientation = orientation
	end
	local oldOrientation = self.oldOrientation

	local product = self.hrp.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local magnitude = product.Magnitude
	if self.externalLocomotion and magnitude >= 0.6 then
		resetLegsForAnimation(self) -- inferred equivalent call
		return
	end
	if self.locomotionSuspended or self.hrp.Anchored then
		magnitude = 0
	end

	local unit = product.Unit
	if unit ~= unit then
		unit = cframe.LookVector.Unit
	end

	local lastPosition = self.lastPosition or position
	self.lastPosition = position
	local product2 = (position - lastPosition) * Vector3.new(1, 0, 1)
	if product2 ~= product2 then
		local _ = Vector3.new()
	end

	local isMoving = magnitude > 2
	self.isMoving = isMoving

	if not self.ikEnabled then
		self:UpdateDistantAnimation(isMoving, magnitude)
		return
	end

	local kind = "full"
	if not self.isLocalPlayer and p then
		if p > 30 then
			kind = "animation"
		elseif p > 15 then
			kind = "reduced"
		end
	end

	if kind == "animation" then
		self:UpdateDistantAnimation(isMoving, magnitude)
		return
	end

	if self._legsResetForAnimation then
		self._legsResetForAnimation = false

		local walk = self.animTracks and self.animTracks.walk
		local idle = self.animTracks and self.animTracks.idle
		if walk and walk.IsPlaying then
			walk:Stop(0.2)
		end
		if idle and idle.IsPlaying then
			idle:Stop(0.2)
		end
	end

	local isGrounded = self.isGrounded
	local wasRunning = self.isSprinting and isMoving

	local now2 = os.clock()

	if isMoving and isGrounded and not wasRunning then
		self.lastMovingTime = now2
		local clamped3 = math.clamp(magnitude / self.maxSpeed, 0, 1)
		self.cycle += self.cycleStep * clamped3 * v
		self.cycle %= 2 * math.pi
		self.stoodStill = false
	else
		local elapsed = now2 - self.lastMovingTime
		if elapsed > 0.1 then
			if self.cycle < math.rad(90) then
				self.cycle = math.max(self.cycle - self.cycleReturnStep * v, 0)
			elseif self.cycle < math.pi then
				self.cycle = math.min(self.cycle + self.cycleReturnStep * v, math.pi)
			elseif self.cycle < math.rad(270) then
				self.cycle = math.max(self.cycle - self.cycleReturnStep * v, math.pi)
			else
				self.cycle += self.cycleReturnStep * v
				if self.cycle >= 2 * math.pi then
					self.cycle = 0
				end
			end
		end
	end

	local isFalling = self._isFalling or self._isJumping
	local target = if wasRunning then (if isFalling then 0.35 else 1) else 0
	self.runWeight.Target = target

	local run = self.animTracks and self.animTracks.run
	if run then
		if wasRunning ~= self._wasRunning then
			if wasRunning then
				self.cycle = 0
				run:Play(0.2)
			else
				run:Stop(0.2)
			end
			self.ik.Motor6Ds["Left Hip"].C0 = self.ik.C0s["Left Hip"]
			self.ik.Motor6Ds["Right Hip"].C0 = self.ik.C0s["Right Hip"]

			self._wasRunning = wasRunning
		end

		if run.IsPlaying then
			run:AdjustWeight(self.runWeight.Position, 0.05)

			local scaledMagnitude = math.clamp(magnitude / 19, 0.5, 1.5)

			local speed = scaledMagnitude

			if hrpCFrame.LookVector:Dot(unit) < -0.3 and self.isLocalPlayer then
				speed = -scaledMagnitude
			end

			run:AdjustSpeed(speed)
		end
	end

	local target2 = hrpCFrame.LookVector.Unit:Dot(unit)
	if target2 ~= target2 or not isMoving then
		target2 = 0
	end
	local target3 = hrpCFrame.RightVector.Unit:Dot(unit)
	if target3 ~= target3 or not isMoving then
		target3 = 0
	end
	self.forwardSpring.Target = target2
	self.rightSpring.Target = target3
	self.armDirection = Util:lerp(self.armDirection, if self.forwardSpring.Position < 0 then -1 else 1, clamped2)

	self.cycleOffset = Util:lerp(self.cycleOffset, if isGrounded and isMoving then 2 else 1, clamped2)

	self.currentDirection = Util:rotateAround(self.currentDirection, unit, 10, clamped, 3)

	local cframe2 = CFrame.new(cframe.Position, cframe.Position + self.currentDirection)

	local now3 = os.clock()
	local v2 = if kind == "reduced" then 30 else 120
	if now3 - self.lastLegUpdate < 1 / v2 then
		return
	end
	self.lastLegUpdate = now3

	for k, kind2 in { "Right", "Left" } do
		local cycle = self.cycle

		if not self.legVars[kind2] then
			self.legVars[kind2] = {
				lastLookVector = hrpCFrame.RightVector.Unit,
				lastLookVectorDelta =
					if self.externalLocomotion then hrpCFrame.LookVector.Unit else hrpCFrame.RightVector.Unit,
				rotateDelta = 0,
			}
		end

		local legVar = self.legVars[kind2]

		if kind2 == "Left" then
			cycle += math.pi
			if cycle > 2 * math.pi then
				cycle -= 2 * math.pi
			end
		end

		if kind2 == "Left" and not self.leftArmControlledByViewmodel then
			local cframe3 = self.ik.C0s["Left Shoulder"] * CFrame.Angles(
				-self.rightSpring.Position * 0.1 * self.armDirection,
				-math.sin(self.cycle) * 0.05 * self.armDirection,
				-math.sin(cycle) * 0.5 * self.armDirection
			)
			self.ik.Motor6Ds["Left Shoulder"].C0 = self.larmNormalStart:Lerp(cframe3, self.larmNormal.Position)
			self.ik.Motor6Ds["Left Shoulder"].C1 = CFrame.Angles(0, 0, 0)
				:Lerp(CFrame.new(0.5, 0.5, 0) * CFrame.Angles(0, math.rad(-90), 0), self.larmNormal.Position)
		elseif kind2 == "Right" and not self.rightArmControlledByViewmodel then
			local cframe3 = self.ik.C0s["Right Shoulder"] * CFrame.Angles(
				self.rightSpring.Position * 0.1 * self.armDirection,
				-math.sin(-self.cycle) * 0.05 * self.armDirection,
				math.sin(cycle) * 0.5 * self.armDirection
			)
			self.ik.Motor6Ds["Right Shoulder"].C0 = self.rarmNormalStart:Lerp(cframe3, self.rarmNormal.Position)
			self.ik.Motor6Ds["Right Shoulder"].C1 = CFrame.Angles(0, 0, 0)
				:Lerp(CFrame.new(-0.5, 0.5, 0) * CFrame.Angles(0, math.rad(90), 0), self.rarmNormal.Position)
		end

		local rightVectorUnit = cframe.RightVector.Unit
		local _unit = cframe.LookVector.Unit

		local position2 = cframe.Position + Vector3.new(0, -3.15, 0) + rightVectorUnit * (0.5 * (k == 2 and -1 or 1))

		local product3 = cframe2
			* CFrame.new(0, math.sin(cycle / self.cycleOffset) * 0.6 + -3.15, math.sin(cycle) * 1.03).Position
		local vector = product3 + rightVectorUnit * (0.5 * (k == 2 and -1 or 1))
		local previousVector = vector

		local _position = CFrame.new(vector, vector + self.currentDirection).Position

		if not isMoving and isGrounded and (self.hadRaycastResult or self.doingShuffle) then
			if
				(kind2 == "Left" and self.cycleOffset <= 1.05 or kind2 == "Right" and self.cycle <= 0)
				and not legVar.finalGoal
			then
				legVar.finalGoal = vector
			end

			if legVar.finalGoal then
				vector = legVar.finalGoal
			end
		else
			legVar.finalGoal = nil
			if not isGrounded then
				legVar.rotateDelta = 0
			end
		end

		local _ = (orientation.Y - oldOrientation.Y) / 180
		local distance = (legVar.lastLookVectorDelta - hrpCFrame.LookVector.Unit).Magnitude

		local cross = legVar.lastLookVectorDelta:Cross(hrpCFrame.LookVector.Unit)

		local dot = cross:Dot(Vector3.yAxis)

		legVar.lastLookVectorDelta = hrpCFrame.LookVector.Unit

		if dot < -0.01 then
			distance *= -1
		end

		legVar.rotateDelta += distance

		if isMoving then
			legVar.rotateDelta = 0
			legVar.lastLookVector = hrpCFrame.RightVector.Unit
		else
			local rotateDelta = legVar.rotateDelta
			local lookMax = self.lookMax

			local v3 = rotateDelta / lookMax
			if k == 1 then
				v3 *= -1
			end

			local flag = false
			if rotateDelta < 0 and v3 <= -0.1 or v3 >= 0.1 and rotateDelta > 0 then
				flag = true
			end

			if
				flag and not self.doingShuffle and math.abs(rotateDelta) > lookMax - 0.2
				or not self.doingShuffle
					and (
						(previousVector - vector).Magnitude >= self.lookMaxDist
						or not self.stoodStill
							and magnitude < 1
							and (previousVector * Vector3.new(1, 0, 1) - vector * Vector3.new(1, 0, 1)).Magnitude >= 0.3
					)
			then
				if magnitude < 1 then
					self.stoodStill = true
				end
				self.doingShuffle = true
				legVar.isPrimaryLeg = true
				self.shuffleStart = os.clock()
				self.shuffleEnd = self.shuffleStart + 0.4
			end

			if self.doingShuffle then
				if not legVar.distanceFromStable then
					legVar.distanceFromStable = (previousVector - vector).Magnitude
				end

				self.oldOrientation = self.hrp.Orientation

				local _ = self.shuffleEnd - os.clock()
				local progress = (os.clock() - self.shuffleStart) / (self.shuffleEnd - self.shuffleStart)

				if progress >= 1 then
					self.doingShuffle = false
					for _, legVar2 in self.legVars do
						legVar2.lastLookVector = hrpCFrame.RightVector.Unit
						legVar2.oldGoal = nil
						legVar2.isPrimaryLeg = nil
						legVar2.lookStrength = nil
						legVar2.distanceFromStable = nil
					end
				elseif progress <= 0.5 and legVar.isPrimaryLeg or progress > 0.5 and not legVar.isPrimaryLeg then
					if progress > 0.5 then
						progress -= 0.5
					end
					if not legVar.oldGoal then
						legVar.oldGoal = vector
						legVar.legUpDirection = self.ik.Part1s[kind2 .. " Hip"].CFrame.UpVector.Unit
					end
					if not legVar.lookStrength then
						legVar.lookStrength = math.abs(rotateDelta) / lookMax
					end
					legVar.rotateDelta = 0
					legVar.finalGoal = nil
					legVar.lastLookVector = hrpCFrame.RightVector.Unit
					local lerped = legVar.oldGoal:Lerp(previousVector, progress * 2)

					vector = lerped
						+ legVar.legUpDirection
							* math.sin(math.pi * (progress * 2))
							* math.clamp(0.45 * legVar.lookStrength, 0.25, 0.3)
				elseif progress > 0.5 and legVar.isPrimaryLeg then
					legVar.lastLookVector = hrpCFrame.RightVector.Unit
				end
			end
		end

		local isLocalPlayer = self.raycastParams
			and (self.isLocalPlayer or not self.isLobby)
			and (self.isLocalPlayer or kind == "full" and not isMoving)
		local v3

		if isLocalPlayer then
			local sum = hrpCFrame * CFrame.new(0, -1, 0) + rightVectorUnit * (0.5 * (k == 2 and -1 or 1))

			local raycastResult = workspace:Raycast(sum.Position, vector - sum.Position, self.raycastParams)

			self.hadRaycastResult = raycastResult ~= nil

			if raycastResult then
				v3 = raycastResult.Position

				if not self.isLocalPlayer then
					self.cachedFloorY = raycastResult.Position.Y
					self.lastRaycastPos = position
				end

				if not self.isLocalPlayer then
					v3 *= Vector3.new(1, 0, 1)
					v3 += Vector3.new(0, position2.Y, 0)
				end
			else
				v3 = vector
			end
		elseif kind == "reduced" and not isMoving and self.cachedFloorY then
			local distance2 = (position - (self.lastRaycastPos or position)).Magnitude
			if distance2 < 2 then
				v3 = Vector3.new(vector.X, self.cachedFloorY, vector.Z)
			else
				local sum = hrpCFrame * CFrame.new(0, -1, 0) + rightVectorUnit * (0.5 * (k == 2 and -1 or 1))

				local raycastResult = workspace:Raycast(sum.Position, vector - sum.Position, self.raycastParams)
				if raycastResult then
					self.cachedFloorY = raycastResult.Position.Y
					self.lastRaycastPos = position
					v3 = Vector3.new(vector.X, self.cachedFloorY, vector.Z)
				else
					v3 = vector
				end
			end
		else
			v3 = vector
		end

		if not isGrounded then
			v3 = position2
		end

		if not wasRunning then
			self.ik:LegIK(kind2, v3)
		end
	end
end

function CharacterAnimator:SetIKEnabled(ikEnabled: boolean)
	if self.ikEnabled == ikEnabled then
		return
	end
	self.ikEnabled = ikEnabled

	if ikEnabled then
		self._legsResetForAnimation = false
		local walk = self.animTracks and self.animTracks.walk
		local idle = self.animTracks and self.animTracks.idle
		if walk and walk.IsPlaying then
			walk:Stop(0.2)
		end
		if idle and idle.IsPlaying then
			idle:Stop(0.2)
		end
	else
		self.cycle = 0
		self.ik.Motor6Ds["Left Hip"].C0 = self.ik.C0s["Left Hip"]
		self.ik.Motor6Ds["Right Hip"].C0 = self.ik.C0s["Right Hip"]
		self.ik.Motor6Ds.Neck.C0 = self.ik.C0s.Neck
		self.ik.Motor6Ds["Left Shoulder"].C0 = self.ik.C0s["Left Shoulder"]
		self.ik.Motor6Ds["Right Shoulder"].C0 = self.ik.C0s["Right Shoulder"]
		self.ik.Motor6Ds["Left Shoulder"].C1 = self.ik.C1s["Left Shoulder"]
		self.ik.Motor6Ds["Right Shoulder"].C1 = self.ik.C1s["Right Shoulder"]

		for _, legVar in self.legVars do
			legVar.finalGoal = nil
			legVar.cachedHipC0 = nil
			legVar.oldGoal = nil
			legVar.rotateDelta = 0
		end
		self.doingShuffle = false
		self.cachedFloorY = nil
		self.lastRaycastPos = nil

		local run = self.animTracks and self.animTracks.run
		if run and run.IsPlaying then
			run:Stop(0.2)
			self._wasRunning = false
		end

		local idle = self.animTracks and self.animTracks.idle
		if idle and not idle.IsPlaying then
			idle:Play(0.2)
		end

		self._legsResetForAnimation = true
	end
end

function CharacterAnimator:SetWeaponEquipped(hasWeaponEquipped: boolean)
	self.hasWeaponEquipped = hasWeaponEquipped

	if hasWeaponEquipped then
		self.leftArmControlledByViewmodel = true
		self.rightArmControlledByViewmodel = true
	else
		self.leftArmControlledByViewmodel = false
		self.rightArmControlledByViewmodel = false
	end
end

function CharacterAnimator:SetArmControl(leftArmControlledByViewmodel: boolean, rightArmControlledByViewmodel: boolean)
	self.leftArmControlledByViewmodel = leftArmControlledByViewmodel
	self.rightArmControlledByViewmodel = rightArmControlledByViewmodel
end

function CharacterAnimator:GetAimTwist()
	return self.aimTwist.Position
end

function CharacterAnimator:GetAimTwistAngle()
	return math.rad(35) * self.aimTwist.Position
end

function CharacterAnimator:Destroy()
	self.isDestroyed = true

	if self._connections then
		for _, connection in pairs(self._connections) do
			connection:Disconnect()
		end
		self._connections = nil
	end

	if self.animTracks then
		for _, animTrack in pairs(self.animTracks) do
			if animTrack.IsPlaying then
				animTrack:Stop(0.05)
			end
		end
		self.animTracks = nil
	end

	self.animator = nil
	self.character = nil
	self.ik = nil
end

return CharacterAnimator