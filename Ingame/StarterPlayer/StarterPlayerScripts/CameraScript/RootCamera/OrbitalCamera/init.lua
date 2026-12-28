local byName = ({})
byName.InitialDistance = 25
byName.MinDistance = 10
byName.MaxDistance = 100
byName.InitialElevation = 35
byName.MinElevation = 35
byName.MaxElevation = 35
byName.ReferenceAzimuth = -45
byName.CWAzimuthTravel = 90
byName.CCWAzimuthTravel = 90
byName.UseAzimuthLimits = false

local v
local min
local max
local useAzimuthLimits
local v2
local minElevation
local maxElevation
local defaultZoom
local minDistance
local maxDistance

local connections = {}

local Players = game:GetService("Players")
local VRService = game:GetService("VRService")

local parentModule = require(script.Parent)

local vector2 = Vector2.new(0, 0)

local newVector3 = Vector3.new
local newCFrame = CFrame.new
local min2 = math.min

local atan2 = math.atan2
local rad = math.rad
local abs = math.abs

local isButtonR3 = false
local isButtonL3 = false
local v3 = 1

local function clamp(value: number, min, max): number -- 6 equivalent calls inferred from this helper
	if max < min then
		max = min
	end
	return math.clamp(value, min, max)
end

local function IsFinite(value): boolean -- 7 equivalent calls inferred from this helper
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function IsFiniteVector3(vector)
	return IsFinite(vector.x) and IsFinite(vector.y) and IsFinite(vector.z) -- inferred equivalent call
end

local function findAngleBetweenXZVectors(a, b): number -- 3 equivalent calls inferred from this helper
	return atan2(b.X * a.Z - b.Z * a.X, b.X * a.X + b.Z * a.Z)
end

local function GetValueObject(childName, p)
	local child = script:FindFirstChild(childName)
	if child then
		return child.Value
	end
	return p
end

local function LoadOrCreateNumberValueParameter(name, className, callback) -- 2 equivalent calls inferred from this helper
	local instance = script:FindFirstChild(name)

	if instance and instance:isA(className) then
		byName[name] = instance.Value
	elseif byName[name] ~= nil then
		instance = Instance.new(className)
		instance.Name = name
		instance.Parent = script
		instance.Value = byName[name]
	else
		print("externalProperties table has no entry for ", name)
		return
	end

	if callback then
		if connections[name] then
			connections[name]:disconnect()
		end
		connections[name] = instance.Changed:connect(function(p)
			byName[name] = p
			callback()
		end)
	end
end

local function SetAndBoundsCheckAzimuthValues() -- 1 equivalent call inferred from this helper
	min = math.rad(byName.ReferenceAzimuth) - math.abs(math.rad(byName.CWAzimuthTravel))
	max = math.rad(byName.ReferenceAzimuth) + math.abs(math.rad(byName.CCWAzimuthTravel))
	useAzimuthLimits = byName.UseAzimuthLimits
	if useAzimuthLimits then
		v = math.max(v, min)
		v = math.min(v, max)
	end
end

local function SetAndBoundsCheckElevationValues() -- 1 equivalent call inferred from this helper
	local minElevation2 = math.max(byName.MinElevation, -80)
	local maxElevation2 = math.min(byName.MaxElevation, 80)

	minElevation = math.rad(math.min(minElevation2, maxElevation2))
	maxElevation = math.rad(math.max(minElevation2, maxElevation2))
	v2 = math.max(v2, minElevation)
	v2 = math.min(v2, maxElevation)
end

local function SetAndBoundsCheckDistanceValues() -- 1 equivalent call inferred from this helper
	minDistance = byName.MinDistance
	maxDistance = byName.MaxDistance
	defaultZoom = math.max(defaultZoom, minDistance)
	defaultZoom = math.min(defaultZoom, maxDistance)
end

local function LoadNumberValueParameters()
	LoadOrCreateNumberValueParameter("InitialElevation", "NumberValue") -- inferred equivalent call
	LoadOrCreateNumberValueParameter("InitialDistance", "NumberValue") -- inferred equivalent call

	LoadOrCreateNumberValueParameter("ReferenceAzimuth", "NumberValue", SetAndBoundsCheckAzimuthValues)
	LoadOrCreateNumberValueParameter("CWAzimuthTravel", "NumberValue", SetAndBoundsCheckAzimuthValues)
	LoadOrCreateNumberValueParameter("CCWAzimuthTravel", "NumberValue", SetAndBoundsCheckAzimuthValues)
	LoadOrCreateNumberValueParameter("MinElevation", "NumberValue", SetAndBoundsCheckElevationValues)
	LoadOrCreateNumberValueParameter("MaxElevation", "NumberValue", SetAndBoundsCheckElevationValues)
	LoadOrCreateNumberValueParameter("MinDistance", "NumberValue", SetAndBoundsCheckDistanceValues)
	LoadOrCreateNumberValueParameter("MaxDistance", "NumberValue", SetAndBoundsCheckDistanceValues)
	LoadOrCreateNumberValueParameter("UseAzimuthLimits", "BoolValue", SetAndBoundsCheckAzimuthValues)

	v = math.rad(byName.ReferenceAzimuth)
	v2 = math.rad(byName.InitialElevation)
	defaultZoom = byName.InitialDistance
	SetAndBoundsCheckAzimuthValues() -- inferred equivalent call
	SetAndBoundsCheckElevationValues() -- inferred equivalent call
	SetAndBoundsCheckDistanceValues() -- inferred equivalent call
end

local function CreateOrbitalCamera()
	local orbitalCamera = parentModule()

	LoadNumberValueParameters()

	orbitalCamera.DefaultZoom = defaultZoom

	local result = 0

	local lastTime = tick()
	orbitalCamera.LastUserPanCamera = tick()

	function orbitalCamera:Update()
		orbitalCamera:ProcessTweens()
		local now = tick()
		local elapsed = now - lastTime
		local userPanningTheCamera = self.UserPanningTheCamera == true
		local currentCamera = workspace.CurrentCamera
		local localPlayer = Players.LocalPlayer
		local humanoid = self:GetHumanoid()
		local cameraSubject = currentCamera and currentCamera.CameraSubject
		local isVehicleSeat = cameraSubject and cameraSubject:IsA("VehicleSeat")

		local isSkateboardPlatform = cameraSubject and cameraSubject:IsA("SkateboardPlatform")

		if lastTime == nil or now - lastTime > 1 then
			orbitalCamera:ResetCameraLook()
			self.LastCameraTransform = nil
		end

		if lastTime then
			local result2 = self:UpdateGamepad()

			if self:ShouldUseVRRotation() then
				self.RotateInput += self:GetVRRotationInput()
			else
				local elapsed2 = min2(0.1, now - lastTime)

				if result2 ~= vector2 then
					userPanningTheCamera = true
					self.RotateInput += result2 * elapsed2
				end

				local sum = 0
				if not isVehicleSeat and not isSkateboardPlatform then
					sum += self.TurningLeft and -120 or 0
					sum += self.TurningRight and 120 or 0
				end

				if sum ~= 0 then
					self.RotateInput += Vector2.new(rad(sum * elapsed2), 0)
					userPanningTheCamera = true
				end
			end
		end

		if userPanningTheCamera then
			result = 0
			orbitalCamera.LastUserPanCamera = tick()
		end

		local flag = now - orbitalCamera.LastUserPanCamera < 2
		local subjectPosition = self:GetSubjectPosition()

		if subjectPosition and localPlayer and currentCamera then
			local zoomCamera = self:ZoomCamera(defaultZoom * v3)

			if not userPanningTheCamera and self.LastCameraTransform then
				local isInFirstPerson = self:IsInFirstPerson()
				if (isVehicleSeat or isSkateboardPlatform) and lastTime and humanoid and humanoid.Torso then
					if isInFirstPerson then
						if
							self.LastSubjectCFrame
							and (isVehicleSeat or isSkateboardPlatform)
							and cameraSubject:IsA("BasePart")
						then
							local x = -findAngleBetweenXZVectors( -- inferred equivalent call
								self.LastSubjectCFrame.lookVector,
								cameraSubject.CFrame.lookVector
							)
							if IsFinite(x) then -- inferred equivalent call
								self.RotateInput += Vector2.new(x, 0)
							end
							result = 0
						end
					elseif not flag then
						local lookVector = humanoid.Torso.CFrame.lookVector
						if isSkateboardPlatform then
							lookVector = cameraSubject.CFrame.lookVector
						end

						result = clamp(0, math.rad(250), result + math.rad(220) * elapsed) -- inferred equivalent call

						local result2 = clamp(0, 1, result * elapsed) -- inferred equivalent call
						if self:IsInFirstPerson() then
							result2 = 1
						end

						local angleBetweenXZVectors = findAngleBetweenXZVectors(lookVector, self:GetCameraLook()) -- inferred equivalent call
						if IsFinite(angleBetweenXZVectors) and abs(angleBetweenXZVectors) > 0.0001 then -- inferred equivalent call
							self.RotateInput += Vector2.new(angleBetweenXZVectors * result2, 0)
						end
					end
				end
			end

			local vrEnabled = VRService.VREnabled
			currentCamera.Focus = vrEnabled and self:GetVRFocus(subjectPosition, elapsed) or newCFrame(subjectPosition)

			local p = currentCamera.Focus.p
			if vrEnabled and not self:IsInFirstPerson() then
				local cameraHeight = self:GetCameraHeight()
				local offset = subjectPosition - currentCamera.CFrame.p
				local magnitude = offset.magnitude

				if zoomCamera < magnitude or self.RotateInput.x ~= 0 then
					local min3 = min2(magnitude, zoomCamera)
					offset = self:RotateCamera(offset.unit * Vector3.new(1, 0, 1), Vector2.new(self.RotateInput.x, 0))
						* min3
					local vector = p - offset
					local lookVector = currentCamera.CFrame.lookVector
					if self.RotateInput.x ~= 0 then
						lookVector = offset
					end
					local vector3 = Vector3.new(vector.x + lookVector.x, vector.y, vector.z + lookVector.z)
					self.RotateInput = vector2

					currentCamera.CFrame = newCFrame(vector, vector3) + newVector3(0, cameraHeight, 0)
				end
			else
				v -= self.RotateInput.x

				if useAzimuthLimits then
					v = clamp(v, min, max) -- inferred equivalent call
				else
					v = v ~= 0 and math.sign(v) * (math.abs(v) % (2 * math.pi)) or 0
				end

				defaultZoom = clamp(zoomCamera, minDistance, maxDistance) -- inferred equivalent call

				v2 = clamp(v2 + self.RotateInput.y, minElevation, maxElevation) -- inferred equivalent call

				local product = defaultZoom * (CFrame.fromEulerAnglesYXZ(-v2, v, 0) * Vector3.zAxis)
				local position = subjectPosition + product

				currentCamera.CFrame = CFrame.new(position, subjectPosition)

				self.RotateInput = vector2
			end

			self.LastCameraTransform = currentCamera.CFrame
			self.LastCameraFocus = currentCamera.Focus
			if (isVehicleSeat or isSkateboardPlatform) and cameraSubject:IsA("BasePart") then
				self.LastSubjectCFrame = cameraSubject.CFrame
			else
				self.LastSubjectCFrame = nil
			end
		end

		lastTime = now
	end

	function orbitalCamera:GetCameraZoom()
		return defaultZoom
	end

	function orbitalCamera:ZoomCamera(value)
		local localPlayer = Players.LocalPlayer
		if localPlayer then
			defaultZoom = clamp(value, minDistance, maxDistance) -- inferred equivalent call
		end

		local _ = self:GetCameraZoom() < 2

		self:UpdateMouseBehavior()
		return self:GetCameraZoom()
	end

	function orbitalCamera:ZoomCameraBy(p)
		local rk4Integrator = self:rk4Integrator(defaultZoom, p, 1)
		self:ZoomCamera(rk4Integrator)
		return self:GetCameraZoom()
	end

	function orbitalCamera:ZoomCameraFixedBy(p)
		return self:ZoomCamera(self:GetCameraZoom() + p)
	end

	function orbitalCamera:SetInitialOrientation(initialOrientation)
		local direction = (initialOrientation.Torso.CFrame.lookVector - Vector3.new(0, 0.23, 0)).unit
		local angleBetweenXZVectors = findAngleBetweenXZVectors(direction, self:GetCameraLook()) -- inferred equivalent call
		local y = math.asin(self:GetCameraLook().y) - math.asin(direction.y)
		if not IsFinite(angleBetweenXZVectors) then -- inferred equivalent call
			angleBetweenXZVectors = 0
		end
		if not IsFinite(y) then -- inferred equivalent call
			y = 0
		end
		self.RotateInput = Vector2.new(angleBetweenXZVectors, y)
	end

	function orbitalCamera:getGamepadPan(userInputState, input)
		if input.UserInputType == orbitalCamera.activeGamepad and input.KeyCode == Enum.KeyCode.Thumbstick2 then
			if isButtonR3 or isButtonL3 then
				if input.Position.Y > 0.2 then
					v3 = 0.96
				elseif input.Position.Y < -0.2 then
					v3 = 1.04
				else
					v3 = 1
				end
			else
				if userInputState == Enum.UserInputState.Cancel then
					orbitalCamera.GamepadPanningCamera = vector2
					return
				end

				local vector2_2 = Vector2.new(input.Position.X, -input.Position.Y)
				if vector2_2.magnitude > 0.2 then
					orbitalCamera.GamepadPanningCamera = Vector2.new(input.Position.X, -input.Position.Y)
				else
					orbitalCamera.GamepadPanningCamera = vector2
				end
			end
		end
	end

	function orbitalCamera:doGamepadZoom(userInputState, input)
		if
			input.UserInputType == orbitalCamera.activeGamepad
			and (input.KeyCode == Enum.KeyCode.ButtonR3 or input.KeyCode == Enum.KeyCode.ButtonL3)
		then
			if userInputState == Enum.UserInputState.Begin then
				isButtonR3 = input.KeyCode == Enum.KeyCode.ButtonR3
				isButtonL3 = input.KeyCode == Enum.KeyCode.ButtonL3
			elseif userInputState == Enum.UserInputState.End then
				if input.KeyCode == Enum.KeyCode.ButtonR3 then
					isButtonR3 = false
				elseif input.KeyCode == Enum.KeyCode.ButtonL3 then
					isButtonL3 = false
				end
				if not isButtonR3 and not isButtonL3 then
					v3 = 1
				end
			end
		end
	end

	function orbitalCamera:BindGamepadInputActions()
		local ContextActionService = game:GetService("ContextActionService")
		ContextActionService:BindAction(
			"OrbitalCamGamepadPan",
			orbitalCamera.getGamepadPan,
			false,
			Enum.KeyCode.Thumbstick2
		)
		ContextActionService:BindAction(
			"OrbitalCamGamepadZoom",
			orbitalCamera.doGamepadZoom,
			false,
			Enum.KeyCode.ButtonR3
		)
		ContextActionService:BindAction(
			"OrbitalCamGamepadZoomAlt",
			orbitalCamera.doGamepadZoom,
			false,
			Enum.KeyCode.ButtonL3
		)
	end

	return orbitalCamera
end

return CreateOrbitalCamera