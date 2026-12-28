local Players = game:GetService("Players")
local parentModule = require(script.Parent)

local vector2 = Vector2.new(0, 0)

local newVector2 = Vector2.new
local newCFrame = CFrame.new
local atan2 = math.atan2
local min = math.min

local function IsFinite(angleBetweenXZVectors): boolean -- 1 equivalent call inferred from this helper
	return angleBetweenXZVectors == angleBetweenXZVectors
		and angleBetweenXZVectors ~= math.huge
		and angleBetweenXZVectors ~= -math.huge
end

local function findAngleBetweenXZVectors(lookVector, cameraLook): number -- 1 equivalent call inferred from this helper
	return atan2(
		cameraLook.X * lookVector.Z - cameraLook.Z * lookVector.X,
		cameraLook.X * lookVector.X + cameraLook.Z * lookVector.Z
	)
end

local function CreateAttachCamera()
	local attachCamera = parentModule()

	local lastTime = tick()
	function attachCamera:Update()
		local now = tick()

		local currentCamera = workspace.CurrentCamera

		if lastTime == nil or now - lastTime > 1 then
			attachCamera:ResetCameraLook()
			self.LastCameraTransform = nil
		end

		local subjectPosition = self:GetSubjectPosition()
		if subjectPosition and currentCamera then
			local cameraZoom = self:GetCameraZoom()
			if cameraZoom <= 0 then
				cameraZoom = 0.1
			end

			local humanoid = self:GetHumanoid()
			if lastTime and humanoid and humanoid.Torso then
				local elapsed = min(0.1, now - lastTime)
				local result = self:UpdateGamepad()
				self.RotateInput += result * elapsed

				local lookVector = humanoid.Torso.CFrame.lookVector

				local angleBetweenXZVectors = findAngleBetweenXZVectors(lookVector, self:GetCameraLook()) -- inferred equivalent call
				if IsFinite(angleBetweenXZVectors) then -- inferred equivalent call
					self.RotateInput = newVector2(angleBetweenXZVectors, self.RotateInput.Y)
				end
			end

			local rotatedCamera = self:RotateCamera(self:GetCameraLook(), self.RotateInput)
			self.RotateInput = vector2

			currentCamera.Focus = newCFrame(subjectPosition)
			local cframe = newCFrame(subjectPosition - cameraZoom * rotatedCamera, subjectPosition)
			currentCamera.CFrame = cframe
			self.LastCameraTransform = cframe
		end
		lastTime = now
	end

	return attachCamera
end

return CreateAttachCamera