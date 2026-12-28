local Players = game:GetService("Players")
local parentModule = require(script.Parent)

local vector2 = Vector2.new(0, 0)

local newCFrame = CFrame.new
local min = math.min

local function CreateFixedCamera()
	local fixedCamera = parentModule()

	local lastTime = tick()
	function fixedCamera:Update()
		local now = tick()

		local currentCamera = workspace.CurrentCamera
		local localPlayer = Players.LocalPlayer
		if lastTime == nil or now - lastTime > 1 then
			fixedCamera:ResetCameraLook()
			self.LastCameraTransform = nil
		end

		if lastTime then
			local elapsed = min(0.1, now - lastTime)
			local result = self:UpdateGamepad()
			self.RotateInput += result * elapsed
		end

		local subjectPosition = self:GetSubjectPosition()
		if subjectPosition and localPlayer and currentCamera then
			local cameraZoom = self:GetCameraZoom()
			if cameraZoom <= 0 then
				cameraZoom = 0.1
			end
			local rotatedCamera = self:RotateCamera(self:GetCameraLook(), self.RotateInput)
			self.RotateInput = vector2

			currentCamera.CFrame = newCFrame(
				currentCamera.CFrame.p,
				currentCamera.CFrame.p + cameraZoom * rotatedCamera
			)
			self.LastCameraTransform = currentCamera.CFrame
		end
		lastTime = now
	end

	return fixedCamera
end

return CreateFixedCamera