local script = script
local utility = script:WaitForChild("Utility")
local remotes = game.ReplicatedStorage.common:WaitForChild("Remotes")

local Enums = require(utility:WaitForChild("Enums"))

local initChasis = remotes:WaitForChild("initChasis")

local CurrentCamera = game.Workspace.CurrentCamera
local Terrain = game.Workspace:WaitForChild("Terrain")

local function lerpNumber(p, turn_brake_boost, t) -- 1 equivalent call inferred from this helper
	return (1 - t) * p + t * turn_brake_boost
end

local function initAttachments(data)
	local diveAttachment = Instance.new("Attachment")
	diveAttachment.Name = "diveAttachment"
	diveAttachment.Parent = Terrain

	local alignPosition = Instance.new("AlignPosition")
	alignPosition.RigidityEnabled = true

	alignPosition.Enabled = false
	alignPosition.Attachment0 = data.rootAttach
	alignPosition.Attachment1 = diveAttachment
	alignPosition.Parent = data.chasis

	local alignOrientation = Instance.new("AlignOrientation")
	alignOrientation.RigidityEnabled = true
	alignOrientation.Enabled = false
	alignOrientation.Attachment0 = data.rootAttach
	alignOrientation.Attachment1 = diveAttachment
	alignOrientation.Parent = data.chasis

	data.humanoid.Died:Connect(function() diveAttachment:Destroy() end)

	return diveAttachment, alignPosition, alignOrientation
end

local PhysBallUtil = {}
local v = { __index = PhysBallUtil }

function PhysBallUtil.new(player)
	local self = {}

	self.control = require(
		player:WaitForChild("PlayerScripts"):WaitForChild("ControlScript"):WaitForChild("MasterControl")
	)

	local function setupCharacter(character)
		self.character = character
		self.humanoid = self.character:WaitForChild("Humanoid")
		self.hrp = self.character:WaitForChild("HumanoidRootPart", 5)
		if not self.hrp then return end
		self.rootAttach = self.hrp:WaitForChild("RootAttachment")

		self.loadingChasis = true

		initChasis:InvokeServer(self.humanoid)

		self.chasis = self.character:WaitForChild("Vehicle")
		self.force = self.chasis:WaitForChild("VectorForce")
		self.force2 = self.chasis:WaitForChild("VectorForce2")

		self.loadingChasis = false
		self.chasisLoaded = true

		self.chasis.Anchored = true

		local worldAttach, alignPosition, alignOrientation = initAttachments(self)

		self._mass = self.chasis:GetMass()
		self._worldAttach = worldAttach
		self._alignPosition = alignPosition
		self._alignOrientation = alignOrientation
		self._fullyInitialized = true
	end

	self.character = player.Character
	if self.character then
		setupCharacter(self.character)
	else
		player.CharacterAdded:Once(setupCharacter)
	end

	self.isActive = false
	self.isGrounded = false
	self.floorMaterial = Enums.Material.Air

	self._floorNormal = Vector3.yAxis
	self._targetVelocity = Vector3.zero
	self._turnForce = Vector3.zero
	self._orientation = CFrame.new()
	self._mode = Enums.PhysBallType.Default

	self.acceleration = 1.25
	self.speed = 25
	self.jumpPower = 55
	self.air_drag_const = 0.2
	self.turn_brake_boost = 15
	self.max_speed = 80

	return setmetatable(self, v)
end

function PhysBallUtil:Destroy()
	self._fullyInitialized = false
	self.chasisLoaded = false
	if self._worldAttach then self._worldAttach:Destroy() end
	if self.chasis then self.chasis:Destroy() end
	self.isActive = false
end

function PhysBallUtil:setActive(p, mode)
	if not self.chasis or not self.chasis.Parent then return end
	self.chasis.Parent = self.character
	self.chasis.Anchored = not p
	self.chasis.CFrame = self.hrp.CFrame
	self.chasis.Velocity = Vector3.new()

	self.hrp.Velocity = Vector3.new()

	self._alignPosition.Enabled = p
	self._alignOrientation.Enabled = p

	self._orientation = self.hrp.CFrame - self.hrp.CFrame.p

	self._mode = mode or Enums.PhysBallType.Default
	self.isActive = p
end

function PhysBallUtil:jump()
	self.chasis:ApplyImpulse(self._floorNormal * 30 * (not self.isGrounded and 1.1 or 1))
end

function PhysBallUtil:update(dt)
	if self.humanoid.Sit or self.humanoid.SeatPart ~= nil then
		if self.isActive then
			self:setActive(false)
		end
		self.isGrounded = true
		self.force.Force = Vector3.zero
		self.slideVector = CFrame.new()
		if self.hrp and self.chasis then
			self.chasis.CFrame = self.hrp.CFrame
		end
		return
	end

	if not self.isActive then
		if self.hrp and self.chasis then
			self.chasis.CFrame = self.hrp.CFrame
		end
		self.slideVector = CFrame.new()
		return
	end

	local raycastParams = RaycastParams.new()
	raycastParams.IgnoreWater = true
	raycastParams.RespectCanCollide = true
	raycastParams.FilterType = Enums.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { self.character, workspace.Ignore, workspace.Zombies }

	local radius = self.chasis.Size.Y / 2 + 0.2
	local spherecast = workspace:Spherecast(
		self.chasis.Position + Vector3.new(0, 0.25, 0),
		radius,
		Vector3.new(0, -0.25, 0),
		raycastParams
	)

	local instance
	local v
	local material

	if spherecast then
		instance = spherecast.Instance
		v = spherecast.Normal
		material = spherecast.Material
	else
		v = Vector3.yAxis
	end

	local distance = spherecast and spherecast.Distance or 5

	self.isGrounded = distance <= 1.3

	self._floorFriction = material and PhysicalProperties.new(material).Friction * 2 or 0
	self._floorMaterial = distance <= self.humanoid.HipHeight and material or Enums.Material.Air
	self._floorNormal = instance and (self.isGrounded and v or self._floorNormal:Lerp(v, math.min(dt * 5, 1)))
		or self._floorNormal:Lerp(Vector3.yAxis, math.min(dt, 1))

	local unit = (CurrentCamera.CFrame.lookVector * Vector3.new(1, 0, 1)).unit
	local cframe = CFrame.new(Vector3.zero, unit)
	local localVector = cframe:vectorToObjectSpace(self._floorNormal)

	local rz = math.atan2(-localVector.X, localVector.Y)
	local rx = math.atan2(localVector.Z, localVector.Y)
	local cframe2 = CFrame.Angles(rx, 0, 0) * CFrame.Angles(0, 0, rz)
	local cframe3 = CFrame.Angles(0, 0, rz) * CFrame.Angles(rx, 0, 0)

	cframe *= cframe2:Lerp(cframe3, 0.5)

	local v2 = 0
	local vector = self.control:GetMoveVector()

	vector = Vector3.new(vector.X, vector.Y, if vector.Z < 0 then 0 else vector.Z)
	local isGrounded = self.isGrounded

	local velocity = self.chasis.Velocity
	local dot = Vector3.yAxis:Dot(self._floorNormal)

	if self._mode == Enums.PhysBallType.Default then
		v2 = self.speed
		vector = vector:Dot(vector) > 0 and vector.unit or vector
	elseif self._mode == Enums.PhysBallType.Dive then
		local min = math.min(self.speed, self.chasis.Velocity.magnitude)
		v2 = (dot < 1 or not self.isGrounded) and min or min * 0.1
		vector = vector:Dot(vector) > 0 and vector.unit or Vector3.zero
	end

	local vector_2 = workspace.Camera.CFrame.LookVector * 10
	local difference = vector_2 - Vector3.new(0, vector_2.Y, 0)

	local product = -velocity * (self.air_drag_const + self._floorFriction)

	local worldVector = cframe:vectorToWorldSpace(vector)
	local product2 = velocity * Vector3.new(1, 0, 1)
	local clamped = 0
	if product2.magnitude > 1 and worldVector.magnitude > 0 then
		clamped = math.clamp(-worldVector.unit:Dot(product2.unit), 0, 1)
	end

	self._orientation = velocity.magnitude > 1
		and self._orientation:lerp(CFrame.new(Vector3.new(), velocity), math.min(dt * 10, 1))
		or self._orientation
	self._turnForce = worldVector * lerpNumber(1, self.turn_brake_boost, clamped) * v2 -- inferred equivalent call
	self.force.Force = (isGrounded and self._turnForce or Vector3.new()) + product

	if product2.magnitude > self.max_speed then
		local vector_3 = product2.unit * self.max_speed
		self.chasis.AssemblyLinearVelocity = Vector3.new(vector_3.X, velocity.Y, vector_3.Z)
	end

	local cframe4 = CFrame.lookAt(self.hrp.CFrame.p, self.hrp.CFrame.p + difference)
	cframe4 -= cframe4.p

	local cframe5 = CFrame.new(self.chasis.CFrame.p + Vector3.new(0, 0.6, 0)) * cframe4
	local cframeLocalVector = cframe5:VectorToObjectSpace(v)
	local angle = math.acos(CFrame.new().LookVector:Dot(CFrame.Angles(cframeLocalVector.z, 0, -cframeLocalVector.x).LookVector))
	self.OnRamp = angle > 0.001
	if not self.slideVector then
		self.slideVector = CFrame.new()
	end
	self.slideVector = self.slideVector:lerp(
		CFrame.Angles(cframeLocalVector.z, 0, -cframeLocalVector.x),
		math.min(dt * 10, 1)
	)
	self._worldAttach.CFrame = cframe5

	if self._floorMaterial == Enums.Material.Water then
		self.chasis.Anchored = true
	end
end

return PhysBallUtil