local Players = game:GetService("Players")
local VRService = game:GetService("VRService")

local parentModule = require(script.Parent)

local newCFrame = CFrame.new
local newVector2 = Vector2.new

local min = math.min

local atan2 = math.atan2
local rad = math.rad
local abs = math.abs

local Climbing = Enum.HumanoidStateType.Climbing
local vector2 = Vector2.new(0, 0)

local function clamp(value, low, high) -- 2 equivalent calls inferred from this helper
	return low < high and low or value > high and value or high
end

local function IsFinite(value): boolean -- 6 equivalent calls inferred from this helper
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function IsFiniteVector3(vector) -- 1 equivalent call inferred from this helper
	return IsFinite(vector.x) and IsFinite(vector.y) and IsFinite(vector.z) -- inferred equivalent call
end

local function findAngleBetweenXZVectors(a, b): number -- 3 equivalent calls inferred from this helper
	return atan2(b.X * a.Z - b.Z * a.X, b.X * a.X + b.Z * a.Z)
end

local function CreateFollowCamera()
	local followCamera = parentModule()

	local result = 0

	local lastTime = tick()
	followCamera.LastUserPanCamera = tick()
	function followCamera:Update()
		followCamera:ProcessTweens()
		local now = tick()
		local elapsed = now - lastTime

		local userPanningTheCamera = self.UserPanningTheCamera == true
		local currentCamera = workspace.CurrentCamera
		local localPlayer = Players.LocalPlayer
		local humanoid = self:GetHumanoid()
		local cameraSubject = currentCamera and currentCamera.CameraSubject
		local v = humanoid and humanoid:GetState() == Climbing
		local isVehicleSeat = cameraSubject and cameraSubject:IsA("VehicleSeat")

		local isSkateboardPlatform = cameraSubject and cameraSubject:IsA("SkateboardPlatform")

		if lastTime == nil or now - lastTime > 1 then
			followCamera:ResetCameraLook()
			self.LastCameraTransform = nil
		end

		if lastTime then
			if self:ShouldUseVRRotation() then
				self.RotateInput += self:GetVRRotationInput()
			else
				local elapsed2 = min(0.1, now - lastTime)
				local sum = 0

				if not isVehicleSeat and not isSkateboardPlatform then
					sum += self.TurningLeft and -120 or 0
					sum += self.TurningRight and 120 or 0
				end

				local result2 = self:UpdateGamepad()
				if result2 ~= Vector2.new(0, 0) then
					userPanningTheCamera = true
					self.RotateInput += result2 * elapsed2
				end

				if sum ~= 0 then
					userPanningTheCamera = true
					self.RotateInput += newVector2(rad(sum * elapsed2), 0)
				end
			end
		end

		if userPanningTheCamera then
			result = 0
			followCamera.LastUserPanCamera = tick()
		end

		local flag = now - followCamera.LastUserPanCamera < 2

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
			elseif self.LastCameraTransform and not userPanningTheCamera then
				local isInFirstPerson = self:IsInFirstPerson()
				if (v or isVehicleSeat or isSkateboardPlatform) and lastTime and humanoid and humanoid.Torso then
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
						if not v and self:IsInFirstPerson() then
							result2 = 1
						end
						local angleBetweenXZVectors = findAngleBetweenXZVectors(lookVector, self:GetCameraLook()) -- inferred equivalent call
						if IsFinite(angleBetweenXZVectors) and abs(angleBetweenXZVectors) > 0.0001 then -- inferred equivalent call
							self.RotateInput += Vector2.new(angleBetweenXZVectors * result2, 0)
						end
					end
				elseif not isInFirstPerson and not flag and not VRService.VREnabled then
					local angleBetweenXZVectors = findAngleBetweenXZVectors( -- inferred equivalent call
						-(self.LastCameraTransform.p - subjectPosition),
						self:GetCameraLook()
					)
					if
						IsFinite(angleBetweenXZVectors) -- inferred equivalent call
						and math.abs(angleBetweenXZVectors) > 0.0001
						and abs(angleBetweenXZVectors) > 0.4 * elapsed
					then
						self.RotateInput += Vector2.new(angleBetweenXZVectors, 0)
					end
				end
			end

			local rotatedCamera = self:RotateCamera(self:GetCameraLook(), self.RotateInput)
			self.RotateInput = vector2

			if VRService.VREnabled then
				currentCamera.Focus = self:GetVRFocus(subjectPosition, elapsed)
			elseif self:IsPortraitMode() then
				currentCamera.Focus = newCFrame(subjectPosition + Vector3.new(0, -3, 0))
			else
				currentCamera.Focus = newCFrame(subjectPosition)
			end
			currentCamera.CFrame = newCFrame(currentCamera.Focus.p - cameraZoom * rotatedCamera, currentCamera.Focus.p)
				+ Vector3.new(0, self:GetCameraHeight(), 0)

			self.LastCameraTransform = currentCamera.CFrame
			self.LastCameraFocus = currentCamera.Focus
			if isVehicleSeat or isSkateboardPlatform and cameraSubject:IsA("BasePart") then
				self.LastSubjectCFrame = cameraSubject.CFrame
			else
				self.LastSubjectCFrame = nil
			end
		end

		lastTime = now
	end

	return followCamera
end

return CreateFollowCamera