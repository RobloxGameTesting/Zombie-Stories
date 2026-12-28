local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local layout = require(ReplicatedStorage.common.skillTree.config.SkillConfig).layout

local function getInitialZoom(): number -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera
	if not currentCamera or currentCamera.ViewportSize.Y <= 0 then
		return 80
	end
	local clamped = math.clamp(currentCamera.ViewportSize.Y / 720, 0.65, 1)
	return math.clamp(clamped * 80, 40, 80)
end

local function thumbstickCurve(value: number): number -- 2 equivalent calls inferred from this helper
	local v = (math.abs(value) - 0.1) / 0.9
	if v <= 0 then
		return 0
	end
	local value2 = (math.exp(v * 2) - 1) / 6.38905609893065
	return math.sign(value) * math.clamp(value2, 0, 1)
end

local SkillTreeCamera = {}
SkillTreeCamera.__index = SkillTreeCamera

function SkillTreeCamera.new()
	local self = setmetatable({}, SkillTreeCamera)

	self.camera = workspace.CurrentCamera
	self.enabled = false
	self.targetPosition = Vector3.new(2500, 500, 2500)
	self.currentZoom = 80
	self.isPanning = false
	self.lastMousePosition = Vector2.zero
	self.connections = {}
	self.fovTweenGeneration = 0

	self.gamepadInput = Vector2.zero
	self.gamepadZoomInput = 0
	self.gamepadPanTime = 0

	self.activeTouches = {}
	self.lastPinchDistance = nil
	self.pinchAccumulator = 0
	self.isTouchPanning = false
	self.lastTouchPosition = Vector2.zero

	self.touchVelocity = Vector3.zero
	self.inertiaVelocity = Vector3.zero

	return self
end

function SkillTreeCamera.getSkillWorldPosition(world: string)
	local position = layout.getPosition(world)
	if not position then
		return nil
	end

	local x = -position.row * 65
	local z = position.column * 65

	return Vector3.new(2500, 500, 2500) + Vector3.new(x, 0, z)
end

function SkillTreeCamera:enable(value: string?)
	if self.enabled then
		return
	end

	self.camera = workspace.CurrentCamera
	self.currentZoom = getInitialZoom() -- inferred equivalent call
	self.enabled = true

	self.camera.CameraType = Enum.CameraType.Scriptable

	local skillWorldPosition = SkillTreeCamera.getSkillWorldPosition(value or "core1")
	if skillWorldPosition then
		self.targetPosition = Vector3.new(skillWorldPosition.X, 500, skillWorldPosition.Z)
	end

	self:connectInputs()

	local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		self:update(dt)
	end)
	table.insert(self.connections, renderSteppedConnection)
end

function SkillTreeCamera:disable()
	self.fovTweenGeneration += 1
	if not self.enabled then
		return
	end

	self.enabled = false

	for _, connection in self.connections do
		connection:Disconnect()
	end
	self.connections = {}

	self.camera.CameraType = Enum.CameraType.Custom
end

function SkillTreeCamera:connectInputs()
	local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, _)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			self.isPanning = true
			self.lastMousePosition = UserInputService:GetMouseLocation()
		end
	end)
	table.insert(self.connections, inputBeganConnection)

	local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			self.isPanning = false
		end
	end)
	table.insert(self.connections, inputEndedConnection)

	local inputChangedConnection = UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.MouseMovement and self.isPanning then
			local mouseLocation = UserInputService:GetMouseLocation()
			local vector = mouseLocation - self.lastMousePosition
			self.lastMousePosition = mouseLocation

			local v = self.currentZoom / 400
			local v2 = 0.3 * v

			self.targetPosition += Vector3.new(vector.Y * v2, 0, -vector.X * v2)
		end

		if input.UserInputType == Enum.UserInputType.MouseWheel and not gameProcessed and self.enabled then
			local z = input.Position.Z
			self.currentZoom = math.clamp(self.currentZoom - z * 10, 40, 400)
		end

		if input.KeyCode == Enum.KeyCode.Thumbstick1 then
			local position = input.Position
			self.gamepadInput = Vector2.new(thumbstickCurve(position.X), thumbstickCurve(position.Y)) -- inferred equivalent call
		end

		if input.KeyCode == Enum.KeyCode.ButtonR2 then
			self.gamepadZoomInput = -input.Position.Z
		elseif input.KeyCode == Enum.KeyCode.ButtonL2 then
			self.gamepadZoomInput = input.Position.Z
		end
	end)
	table.insert(self.connections, inputChangedConnection)

	local inputBeganConnection2 = UserInputService.InputBegan:Connect(function(input, _)
		if input.UserInputType == Enum.UserInputType.Touch then
			self.activeTouches[input] = Vector2.new(input.Position.X, input.Position.Y)

			self.inertiaVelocity = Vector3.zero
			self.touchVelocity = Vector3.zero

			local count = 0
			for _ in self.activeTouches do
				count += 1
			end

			if count == 1 then
				self.isTouchPanning = true
				self.lastTouchPosition = Vector2.new(input.Position.X, input.Position.Y)
			else
				self.isTouchPanning = false
			end
		end
	end)
	table.insert(self.connections, inputBeganConnection2)

	local inputEndedConnection2 = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			self.activeTouches[input] = nil
			self.lastPinchDistance = nil
			self.pinchAccumulator = 0

			local count = 0
			for _ in self.activeTouches do
				count += 1
			end

			if count == 1 then
				for k, _ in self.activeTouches do
					self.isTouchPanning = true
					self.lastTouchPosition = Vector2.new(k.Position.X, k.Position.Y)
					return
				end
			elseif count == 0 then
				self.isTouchPanning = false

				local magnitude = self.touchVelocity.Magnitude
				if magnitude > 0.5 then
					if magnitude > 800 then
						self.inertiaVelocity = self.touchVelocity.Unit * 800
					else
						self.inertiaVelocity = self.touchVelocity
					end
				end
				self.touchVelocity = Vector3.zero
			end
		end
	end)
	table.insert(self.connections, inputEndedConnection2)

	local inputChangedConnection2 = UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			if self.activeTouches[input] then
				self.activeTouches[input] = Vector2.new(input.Position.X, input.Position.Y)
			end

			local count = 0
			local activeTouches = {}
			for _, activeTouch in self.activeTouches do
				count += 1
				table.insert(activeTouches, activeTouch)
			end

			if count == 1 and self.isTouchPanning then
				local vector2 = Vector2.new(input.Position.X, input.Position.Y)
				local vector = vector2 - self.lastTouchPosition
				self.lastTouchPosition = vector2

				local v = self.currentZoom / 400
				local v2 = 0.5 * v

				local vector3 = Vector3.new(vector.Y * v2, 0, -vector.X * v2)

				self.targetPosition += vector3

				local scaledVector3 = vector3 * 60
				self.touchVelocity = self.touchVelocity:Lerp(scaledVector3, 0.5)
			elseif count == 2 then
				local distance = (activeTouches[1] - activeTouches[2]).Magnitude

				if self.lastPinchDistance then
					local difference = self.lastPinchDistance - distance
					self.pinchAccumulator += difference

					while math.abs(self.pinchAccumulator) >= 50 do
						if self.pinchAccumulator > 0 then
							self.currentZoom = math.clamp(self.currentZoom + 20, 40, 400)
							self.pinchAccumulator -= 50
						else
							self.currentZoom = math.clamp(self.currentZoom - 20, 40, 400)
							self.pinchAccumulator += 50
						end
					end
				end

				self.lastPinchDistance = distance
			end
		end
	end)
	table.insert(self.connections, inputChangedConnection2)
end

function SkillTreeCamera:clampToBounds()
	self.targetPosition = Vector3.new(
		math.clamp(self.targetPosition.X, 2010, 2665),
		self.targetPosition.Y,
		math.clamp(self.targetPosition.Z, 2140, 2860)
	)
end

function SkillTreeCamera:update(dt: number)
	if not self.enabled then
		return
	end

	local sum = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		sum += Vector3.xAxis
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		sum += Vector3.new(-1, 0, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		sum += Vector3.new(0, 0, -1)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		sum += Vector3.zAxis
	end

	if sum.Magnitude > 0 then
		local v = self.currentZoom / 400
		local v2 = 200 * v
		self.targetPosition += sum.Unit * v2 * dt
	end

	if self.gamepadInput.Magnitude > 0 then
		self.gamepadPanTime += dt

		local v = math.min(self.gamepadPanTime / 1.5, 1)

		v *= v

		local v2 = v * 400 + 200

		local v3 = self.currentZoom / 400
		local product = v2 * v3

		self.targetPosition += Vector3.new(
			self.gamepadInput.Y * product * dt,
			0,
			self.gamepadInput.X * product * dt
		)
	else
		self.gamepadPanTime = 0
	end

	if self.gamepadZoomInput ~= 0 then
		self.currentZoom = math.clamp(self.currentZoom + self.gamepadZoomInput * 100 * dt, 40, 400)
	end

	if self.inertiaVelocity.Magnitude > 0.5 then
		self.targetPosition += self.inertiaVelocity * dt
		self.inertiaVelocity *= math.exp(dt * -5)
	else
		self.inertiaVelocity = Vector3.zero
	end

	self:clampToBounds()

	local position = self.targetPosition + Vector3.new(0, self.currentZoom, 0)

	local targetPosition = self.targetPosition

	self.camera.CFrame = CFrame.lookAt(position, targetPosition) * CFrame.Angles(math.rad(1), 0, 0)
end

function SkillTreeCamera:focusSkill(p: string)
	local skillWorldPosition = SkillTreeCamera.getSkillWorldPosition(p)
	if skillWorldPosition then
		self.targetPosition = Vector3.new(skillWorldPosition.X, 500, skillWorldPosition.Z)
	end
end

function SkillTreeCamera:setFieldOfView(fieldOfView: number)
	self.fovTweenGeneration += 1
	self.camera.FieldOfView = fieldOfView
end

function SkillTreeCamera:tweenFieldOfView(fieldOfView: number, value: number?, callback)
	local v = value or 0.5
	local cameraFieldOfView = self.camera.FieldOfView
	local elapsed = 0
	self.fovTweenGeneration += 1
	local fovTweenGeneration = self.fovTweenGeneration

	task.spawn(function()
		while elapsed < v do
			local dt = task.wait()
			if fovTweenGeneration ~= self.fovTweenGeneration then
				return
			end
			elapsed += dt
			local progress = math.min(elapsed / v, 1)

			local remaining = 1 - (1 - progress) ^ 2
			self.camera.FieldOfView = cameraFieldOfView + (fieldOfView - cameraFieldOfView) * remaining
		end
		if fovTweenGeneration ~= self.fovTweenGeneration then
			return
		end
		self.camera.FieldOfView = fieldOfView

		if callback then
			callback()
		end
	end)
end

function SkillTreeCamera.getDefaultFOV(): number
	return 70
end

function SkillTreeCamera.getTransitionFOVStart(): number
	return 1
end

function SkillTreeCamera.getBounds(): (number, number, number, number)
	return 2010, 2665, 2140, 2860
end

function SkillTreeCamera.getTreeOrigin()
	return Vector3.new(2500, 500, 2500)
end

return SkillTreeCamera