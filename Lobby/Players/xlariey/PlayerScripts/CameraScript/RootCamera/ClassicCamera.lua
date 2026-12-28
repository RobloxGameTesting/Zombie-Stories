local Players = game:GetService("Players")
local VRService = game:GetService("VRService")

local parentModule = require(script.Parent)

local vector2 = Vector2.new(0, 0)

local newVector3 = Vector3.new
local newCFrame = CFrame.new
local min = math.min

local atan2 = math.atan2
local rad = math.rad
local abs = math.abs

local function clamp(value, low, high) -- 2 equivalent calls inferred from this helper
	return low < high and low or value > high and value or high
end

local function IsFinite(value): boolean -- 5 equivalent calls inferred from this helper
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function IsFiniteVector3(vector) -- 1 equivalent call inferred from this helper
	return IsFinite(vector.x) and IsFinite(vector.y) and IsFinite(vector.z) -- inferred equivalent call
end

local function findAngleBetweenXZVectors(lookVector, p): number -- 2 equivalent calls inferred from this helper
	return atan2(p.X * lookVector.Z - p.Z * lookVector.X, p.X * lookVector.X + p.Z * lookVector.Z)
end

local function CreateClassicCamera()
	local classicCamera = parentModule()

	local result = 0

	local lastTime = tick()
	classicCamera.LastUserPanCamera = tick()
	function classicCamera:Update()
		classicCamera:ProcessTweens()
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
			classicCamera:ResetCameraLook()
			self.LastCameraTransform = nil
		end

		if lastTime then
			local result2 = self:UpdateGamepad()

			if self:ShouldUseVRRotation() then
				self.RotateInput += self:GetVRRotationInput()
			else
				local elapsed2 = min(0.1, now - lastTime)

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
			classicCamera.LastUserPanCamera = tick()
		end

		local flag = now - classicCamera.LastUserPanCamera < 2
		local subjectPosition = self:GetSubjectPosition()

		if subjectPosition and localPlayer and currentCamera then
			local cameraZoom = self:GetCameraZoom()
			if cameraZoom < 0.5 then
				cameraZoom = 0.5
			end

			if self:GetShiftLock() and not self:IsInFirstPerson() then
				local rotatedCamera = self:RotateCamera(self:GetCameraLook(), self.RotateInput)
				local vector = (rotatedCamera * Vector3.new(1, 0, 1)):Cross(Vector3.yAxis).unit * 1.75
				if IsFiniteVector3(vector) then -- inferred equivalent call
					subjectPosition += vector
				end
			elseif not userPanningTheCamera and self.LastCameraTransform then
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

				if cameraZoom < magnitude or self.RotateInput.x ~= 0 then
					local min2 = min(magnitude, cameraZoom)
					offset = self:RotateCamera(offset.unit * Vector3.new(1, 0, 1), Vector2.new(self.RotateInput.x, 0))
						* min2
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
				local rotatedCamera = self:RotateCamera(self:GetCameraLook(), self.RotateInput)
				self.RotateInput = vector2
				currentCamera.CFrame = newCFrame(p - cameraZoom * rotatedCamera, p)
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

	return classicCamera
end

return CreateClassicCamera